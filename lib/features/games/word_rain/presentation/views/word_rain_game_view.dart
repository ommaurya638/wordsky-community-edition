import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:wordsky_community_edition/core/constants/wr_theme.dart';
import 'package:wordsky_community_edition/core/utils/app_logger.dart';
import 'package:wordsky_community_edition/routes/route_paths.dart';
import 'package:wordsky_community_edition/routes/safe_back_scope.dart';

import '../../data/levels/word_rain_levels.dart';
import '../../domain/models/word_rain_level.dart';
import '../audio/word_rain_audio_service.dart';
import '../audio/word_rain_music.dart';
import '../controllers/word_rain_controller.dart';
import '../controllers/word_rain_progress_controller.dart';
import '../painters/particle_effects_painter.dart';
import '../widgets/falling_word_capsule.dart';
import '../widgets/word_rain_hud.dart';
import '../widgets/word_rain_pause_dialog.dart';
import '../widgets/word_rain_result_dialog.dart';

class WordRainGameView extends ConsumerStatefulWidget {
  final int levelNumber;

  const WordRainGameView({super.key, required this.levelNumber});

  @override
  ConsumerState<WordRainGameView> createState() => _WordRainGameViewState();
}

class _WordRainGameViewState extends ConsumerState<WordRainGameView>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late Ticker _ticker;
  late WordRainController _controller;
  late WordRainAudioService _audioService;
  late WordRainLevel _level;
  Duration? _lastElapsed;
  late final ValueNotifier<WordRainGameState> _hudState;
  late final ValueNotifier<int> _countdown;
  late GameStatus _renderedStatus;
  double _ambientAnimValue = 0.0;
  Future<bool>? _progressSave;
  bool _openingNextLevel = false;
  int _previousBestScore = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _level = WordRainLevels.getLevel(widget.levelNumber);

    final progress = ref.read(wordRainProgressProvider);
    _previousBestScore = progress.getHighScoreForLevel(widget.levelNumber);
    _audioService = WordRainAudioService(
      sfxEnabled: progress.soundSfxEnabled,
      musicEnabled: progress.musicEnabled,
      music: ref.read(wordRainMusicProvider),
    );
    _controller = WordRainController(
      level: _level,
      audioService: _audioService,
    );
    _hudState = ValueNotifier(_controller.state);
    _countdown = ValueNotifier(_controller.state.countdownSeconds.ceil());
    _renderedStatus = _controller.state.status;
    _controller.addListener(_onGameStateChanged);
    _ticker = createTicker(_onTick)..start();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _audioService.warmUp();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _audioService.hapticsEnabled = WRHaptics.enabledOf(context);
    if (!TickerMode.valuesOf(context).enabled) _controller.pauseGame();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final suspended = state != AppLifecycleState.resumed;
    _audioService.setEffectsSuspended(suspended);
    if (suspended) _controller.pauseGame();
  }

  void _onTick(Duration elapsed) {
    final previous = _lastElapsed;
    _lastElapsed = elapsed;
    if (previous == null) return;
    final dt =
        (elapsed - previous).inMicroseconds / Duration.microsecondsPerSecond;
    final clampedDt = dt.clamp(0.0, 0.05);
    _ambientAnimValue = (_ambientAnimValue + clampedDt * 0.25) % 1.0;
    _controller.update(clampedDt);
  }

  void _onGameStateChanged() {
    if (!mounted) return;
    final state = _controller.state;
    final status = state.status;
    final running =
        status == GameStatus.playing || status == GameStatus.countdown;
    if (running && !_ticker.isActive) {
      _lastElapsed = null;
      _ticker.start();
    } else if (!running && _ticker.isActive) {
      _ticker.stop();
    }
    if (status == GameStatus.won) {
      _progressSave ??= _saveProgress(state);
    }
    final hud = _hudState.value;
    if (hud.score != state.score ||
        hud.combo != state.combo ||
        hud.lives != state.lives ||
        hud.wordsCaught != state.wordsCaught ||
        hud.timeRemaining.ceil() != state.timeRemaining.ceil() ||
        hud.progressPercentage != state.progressPercentage) {
      _hudState.value = state;
    }
    if (status == GameStatus.countdown) {
      _countdown.value = state.countdownSeconds.ceil();
    }
    if (status != _renderedStatus) {
      setState(() => _renderedStatus = status);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    _controller.removeListener(_onGameStateChanged);
    _hudState.dispose();
    _countdown.dispose();
    _controller.dispose();
    _audioService.dispose();
    super.dispose();
  }

  Future<bool> _saveProgress(WordRainGameState state) async {
    try {
      await ref
          .read(wordRainProgressProvider.notifier)
          .completeLevel(
            levelNumber: _level.levelNumber,
            score: state.score,
            stars: state.starsEarned,
          );
      return true;
    } catch (error) {
      AppLogger.warn(
        'Could not save level result (${error.runtimeType}).',
        'Progress',
      );
      return false;
    }
  }

  void _restartGame() {
    final progress = ref.read(wordRainProgressProvider);
    _previousBestScore = progress.getHighScoreForLevel(widget.levelNumber);
    _progressSave = null;
    _controller.restartGame();
  }

  Future<void> _goToNextLevel() async {
    if (_openingNextLevel) return;
    _openingNextLevel = true;
    final saved = await (_progressSave ??= _saveProgress(_controller.state));
    if (!mounted || _controller.state.status != GameStatus.won) {
      _openingNextLevel = false;
      return;
    }
    if (!saved) {
      _openingNextLevel = false;
      _progressSave = null;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Progress could not be saved. Try Next Level again.'),
        ),
      );
      return;
    }
    final next = widget.levelNumber + 1;
    if (next <= WordRainLevels.count) {
      _audioService.retainMusicForNextLevel();
      context.pushReplacement('${RoutePaths.wordRainGame}?level=$next');
    } else {
      context.pushReplacement(RoutePaths.wordRainLevels);
    }
  }

  void _exitToLevelSelect() => context.go(RoutePaths.wordRainLevels);

  @override
  Widget build(BuildContext context) {
    ref.listen(
      wordRainProgressProvider.select(
        (progress) => (progress.soundSfxEnabled, progress.musicEnabled),
      ),
      (_, settings) {
        _audioService.sfxEnabled = settings.$1;
        _audioService.musicEnabled = settings.$2;
        if (_renderedStatus == GameStatus.paused) setState(() {});
      },
    );

    final gameState = _controller.state;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final isActiveRound =
        gameState.status == GameStatus.playing ||
        gameState.status == GameStatus.countdown;
    final canPopSafely = !isActiveRound && SafeBackScope.canPopSafely(context);

    return PopScope(
      canPop: canPopSafely,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (isActiveRound) {
          _controller.pauseGame();
        } else {
          SafeBackScope.goBack(
            context,
            fallbackRoute: RoutePaths.wordRainLevels,
          );
        }
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: const Color(0xFF163852),
          body: Stack(
            children: [
              Column(
                verticalDirection: VerticalDirection.up,
                children: [
                  Expanded(
                    child: SafeArea(
                      top: false,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          _controller.updateViewportSize(
                            constraints.biggest,
                            textScaler: MediaQuery.textScalerOf(context),
                            boldText: MediaQuery.boldTextOf(context),
                          );
                          return Stack(
                            clipBehavior: Clip.none,
                            fit: StackFit.expand,
                            children: [
                              const Positioned(
                                top: -26,
                                left: 0,
                                right: 0,
                                bottom: 0,
                                child: IgnorePointer(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Color(0xFF1570DB),
                                          Color(0xFF4CA8F5),
                                          Color(0xFFB3E8FF),
                                          Color(0xFF7FD14B),
                                          Color(0xFF3E9429),
                                        ],
                                        stops: [0.0, 0.36, 0.78, 0.80, 1.0],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              ClipRect(
                                key: const ValueKey('word-rain-playfield'),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    ListenableBuilder(
                                      listenable: _controller,
                                      builder: (_, _) => Stack(
                                        clipBehavior: Clip.none,
                                        children: [
                                          for (final word
                                              in _controller.state.activeWords)
                                            if (word.visualRect.top >= 0)
                                              FallingWordCapsule(
                                                key: ValueKey(word.id),
                                                word: word,
                                                worldAccentColor:
                                                    WRTheme.chapterAccent(0),
                                                worldPrimaryColor:
                                                    WRTheme.green,
                                                onTap:
                                                    _controller.handleTapWord,
                                              ),
                                        ],
                                      ),
                                    ),
                                    if (!reducedMotion)
                                      IgnorePointer(
                                        child: RepaintBoundary(
                                          child: CustomPaint(
                                            painter: ParticleEffectsPainter(
                                              controller: _controller,
                                              phase: () => _ambientAnimValue,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                  RepaintBoundary(
                    child: ValueListenableBuilder<WordRainGameState>(
                      valueListenable: _hudState,
                      builder: (_, state, _) => WordRainHud(
                        gameState: state,
                        onPause: _controller.pauseGame,
                      ),
                    ),
                  ),
                ],
              ),
              if (gameState.status == GameStatus.countdown)
                Positioned.fill(
                  child: ValueListenableBuilder<int>(
                    valueListenable: _countdown,
                    builder: (_, count, _) =>
                        _CountdownOverlay(count: count, level: _level),
                  ),
                ),
              if (gameState.status == GameStatus.paused)
                Positioned.fill(
                  child: Container(
                    color: WRTheme.navy.withValues(alpha: 0.45),
                    child: Center(
                      child: SingleChildScrollView(
                        child: WordRainPauseDialog(
                          onResume: _controller.resumeGame,
                          onRestart: _restartGame,
                          onExit: _exitToLevelSelect,
                          sfxEnabled: _audioService.sfxEnabled,
                          musicEnabled: _audioService.musicEnabled,
                          onToggleSfx: () => ref
                              .read(wordRainProgressProvider.notifier)
                              .toggleSfx(),
                          onToggleMusic: () => ref
                              .read(wordRainProgressProvider.notifier)
                              .toggleMusic(),
                        ),
                      ),
                    ),
                  ),
                ),
              if (gameState.status == GameStatus.won ||
                  gameState.status == GameStatus.gameOver)
                Positioned.fill(
                  child: Container(
                    color: WRTheme.navy.withValues(alpha: 0.50),
                    child: Center(
                      child: SingleChildScrollView(
                        child: WordRainResultDialog(
                          gameState: gameState,
                          previousBestScore: _previousBestScore,
                          onNextLevel: _goToNextLevel,
                          onReplay: _restartGame,
                          onLevelSelect: _exitToLevelSelect,
                          onStarReveal: _audioService.playStarReveal,
                          allLevelsCompleted:
                              gameState.status == GameStatus.won &&
                              widget.levelNumber == WordRainLevels.count,
                          totalStars: ref
                              .read(wordRainProgressProvider)
                              .totalStarsEarned,
                          hasNextLevel:
                              widget.levelNumber < WordRainLevels.count,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CountdownOverlay extends StatelessWidget {
  final int count;
  final WordRainLevel level;

  const _CountdownOverlay({required this.count, required this.level});

  @override
  Widget build(BuildContext context) {
    final isGo = count <= 0;
    return Container(
      color: WRTheme.navy.withValues(alpha: 0.32),
      padding: const EdgeInsets.symmetric(horizontal: 28.0),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 22.0,
                vertical: 18.0,
              ),
              decoration: WRTheme.cardDecoration(radius: 22.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Level ${level.levelNumber}',
                    style: WRTheme.titleMedium.copyWith(color: WRTheme.green),
                  ),
                  const SizedBox(height: 8.0),
                  Text(
                    level.targetCategory,
                    textAlign: TextAlign.center,
                    style: WRTheme.titleLarge,
                  ),
                  const SizedBox(height: 4.0),
                  Text(
                    level.targetDescription,
                    textAlign: TextAlign.center,
                    style: WRTheme.body,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24.0),
            Text(
              isGo ? 'Go!' : '$count',
              style: TextStyle(
                fontSize: 64.0,
                fontWeight: FontWeight.w900,
                color: isGo ? WRTheme.green : WRTheme.orange,
                height: 1.0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
