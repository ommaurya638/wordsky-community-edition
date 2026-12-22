import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/enums/game_objective_type.dart';
import '../../domain/models/difficulty_config.dart';
import '../../domain/models/falling_word_object.dart';
import '../../domain/models/game_particle.dart';
import '../../domain/models/word_rain_level.dart';
import '../audio/word_rain_audio_service.dart';
import '../widgets/word_tile_typography.dart';

enum GameStatus { countdown, playing, paused, won, gameOver }

class WordRainGameState {
  final WordRainLevel level;
  final DifficultyConfig difficulty;
  final GameStatus status;
  final int score;
  final int combo;
  final int maxCombo;
  final int lives;
  final int wordsCaught;
  final int correctTaps;
  final int wrongTaps;
  final int missedWords;
  final double timeRemaining;
  final List<FallingWordObject> activeWords;
  final List<GameParticle> activeParticles;
  final int starsEarned;
  final double countdownSeconds;
  final double screenShake;

  const WordRainGameState({
    required this.level,
    required this.difficulty,
    this.status = GameStatus.countdown,
    this.score = 0,
    this.combo = 1,
    this.maxCombo = 1,
    this.lives = 5,
    this.wordsCaught = 0,
    this.correctTaps = 0,
    this.wrongTaps = 0,
    this.missedWords = 0,
    this.timeRemaining = 45.0,
    this.activeWords = const [],
    this.activeParticles = const [],
    this.starsEarned = 0,
    this.countdownSeconds = 2.0,
    this.screenShake = 0.0,
  });

  double get accuracy {
    final total = correctTaps + wrongTaps + missedWords;
    if (total == 0) return 100.0;
    return ((correctTaps / total) * 100.0).clamp(0.0, 100.0);
  }

  int get bestStreak => maxCombo - 1;
  int get tapCount => correctTaps + wrongTaps;
  double get tapAccuracy => tapCount == 0 ? 0 : 100 * correctTaps / tapCount;

  double get progressPercentage {
    switch (level.objectiveType) {
      case GameObjectiveType.catchWords:
        return (wordsCaught / level.objectiveValue).clamp(0.0, 1.0);
      case GameObjectiveType.reachScore:
        return (score / level.objectiveValue).clamp(0.0, 1.0);
      case GameObjectiveType.surviveTime:
        final elapsed = level.timeLimitSeconds - timeRemaining;
        return (elapsed / level.timeLimitSeconds).clamp(0.0, 1.0);
      case GameObjectiveType.comboStreak:
        return (combo / level.objectiveValue).clamp(0.0, 1.0);
    }
  }

  WordRainGameState copyWith({
    WordRainLevel? level,
    DifficultyConfig? difficulty,
    GameStatus? status,
    int? score,
    int? combo,
    int? maxCombo,
    int? lives,
    int? wordsCaught,
    int? correctTaps,
    int? wrongTaps,
    int? missedWords,
    double? timeRemaining,
    List<FallingWordObject>? activeWords,
    List<GameParticle>? activeParticles,
    int? starsEarned,
    double? countdownSeconds,
    double? screenShake,
  }) {
    return WordRainGameState(
      level: level ?? this.level,
      difficulty: difficulty ?? this.difficulty,
      status: status ?? this.status,
      score: score ?? this.score,
      combo: combo ?? this.combo,
      maxCombo: maxCombo ?? this.maxCombo,
      lives: lives ?? this.lives,
      wordsCaught: wordsCaught ?? this.wordsCaught,
      correctTaps: correctTaps ?? this.correctTaps,
      wrongTaps: wrongTaps ?? this.wrongTaps,
      missedWords: missedWords ?? this.missedWords,
      timeRemaining: timeRemaining ?? this.timeRemaining,
      activeWords: activeWords ?? this.activeWords,
      activeParticles: activeParticles ?? this.activeParticles,
      starsEarned: starsEarned ?? this.starsEarned,
      countdownSeconds: countdownSeconds ?? this.countdownSeconds,
      screenShake: screenShake ?? this.screenShake,
    );
  }
}

/// Core falling-word gameplay controller for WordSky Community Edition.
///
/// Manages a straightforward countdown -> playing -> won/gameOver loop,
/// lane-based word spawning, tap evaluation, simple combo scoring, and
/// bounded particle effects.
class WordRainController extends ChangeNotifier {
  final WordRainAudioService audioService;
  final WordRainLevel _startingLevel;
  late WordRainGameState state;
  Size viewportSize = const Size(360, 640);
  TextScaler _tileTextScaler = TextScaler.noScaling;
  bool _tileBoldText = false;
  final Map<String, double> _labelWidths = {};
  final math.Random _random;

  double _spawnTimerMs = 0;
  int _objectIdCounter = 0;
  int _lastCountdownSecond = 2;
  GameStatus _statusBeforePause = GameStatus.playing;
  final List<String> _recentWords = [];
  int _nextLane = 0;

  WordRainController({
    required WordRainLevel level,
    required this.audioService,
    math.Random? wordRandom,
  }) : _startingLevel = level,
       _random = wordRandom ?? math.Random() {
    state = _initialState();
  }

  WordRainGameState _initialState() => WordRainGameState(
    level: _startingLevel,
    difficulty: DifficultyConfig.forLevel(_startingLevel.levelNumber),
    lives: _startingLevel.initialLives,
    timeRemaining: _startingLevel.timeLimitSeconds.toDouble(),
  );

  void updateViewportSize(
    Size size, {
    TextScaler textScaler = TextScaler.noScaling,
    bool boldText = false,
  }) {
    if (size.width <= 50 || size.height <= 50) return;
    if (size == viewportSize &&
        textScaler == _tileTextScaler &&
        boldText == _tileBoldText) {
      return;
    }
    if (textScaler != _tileTextScaler || boldText != _tileBoldText) {
      _tileTextScaler = textScaler;
      _tileBoldText = boldText;
      _labelWidths.clear();
    }
    final widthRatio = size.width / viewportSize.width;
    viewportSize = size;
    for (final word in state.activeWords) {
      word.width = _tileWidth(word.text);
      word.baseLaneX *= widthRatio;
      word.x = _tileCenter(word.x * widthRatio, word.width);
    }
  }

  void update(double dt) {
    if (state.status == GameStatus.paused ||
        state.status == GameStatus.won ||
        state.status == GameStatus.gameOver) {
      return;
    }

    if (state.status == GameStatus.countdown) {
      final newCountdown = state.countdownSeconds - dt;
      final currentSec = newCountdown.ceil();
      final secondChanged = currentSec != _lastCountdownSecond;
      if (secondChanged && currentSec > 0) {
        _lastCountdownSecond = currentSec;
        audioService.playCountdownTick();
      }
      if (newCountdown <= 0) {
        audioService.playCountdownGo();
        audioService.startMusic();
        state = state.copyWith(
          status: GameStatus.playing,
          countdownSeconds: 0,
          activeWords: _generateInitialWords(),
        );
      } else {
        state = state.copyWith(countdownSeconds: newCountdown);
      }
      if (secondChanged || newCountdown <= 0) notifyListeners();
      return;
    }

    final step = math.min(dt, state.timeRemaining);
    final newTime = state.timeRemaining - step;
    final previousSeconds = state.timeRemaining.ceil();
    if (newTime <= 0.000001) {
      state = state.copyWith(timeRemaining: 0);
      if (!_checkObjectiveProgress(timeExpired: true)) {
        _triggerGameOver();
      }
      return;
    }
    if (newTime.ceil() <= 5 && newTime.ceil() != previousSeconds) {
      audioService.playCountdownTick();
    }

    final newShake = (state.screenShake - dt * 4.5).clamp(0.0, 1.0);
    final bottomThreshold = viewportSize.height - 42.0;
    final updatedWords = <FallingWordObject>[];
    var activeLiving = 0;

    for (final word in state.activeWords) {
      if (word.isTapped) {
        word.tapAnimProgress += dt * 4.5;
        if (word.tapAnimProgress < 1.0) updatedWords.add(word);
        continue;
      }

      word.swayTime += dt * word.swaySpeed;
      word.x = _tileCenter(
        word.baseLaneX + math.sin(word.swayTime) * word.swayAmplitude,
        word.width,
      );
      word.y += word.speed * dt;

      if (word.y >= bottomThreshold) {
        if (word.isCorrect) {
          audioService.playMiss();
          _spawnMissFeedback(word.x, bottomThreshold);
          state = state.copyWith(combo: 1, missedWords: state.missedWords + 1);
        } else {
          _spawnBottomSplash(word.x, bottomThreshold);
        }
      } else {
        updatedWords.add(word);
        activeLiving++;
      }
    }

    _spawnTimerMs += dt * 1000.0;
    if (_spawnTimerMs >= state.difficulty.spawnIntervalMs &&
        activeLiving < state.difficulty.maxSimultaneousWords) {
      final word = _spawnWord(updatedWords);
      if (word != null) updatedWords.add(word);
      _spawnTimerMs = 0;
    }

    final survivingParticles = <GameParticle>[];
    for (final particle in state.activeParticles) {
      particle.update(dt);
      if (particle.isDead) {
        particle.dispose();
      } else {
        survivingParticles.add(particle);
      }
    }

    state = state.copyWith(
      timeRemaining: newTime,
      activeWords: updatedWords,
      activeParticles: survivingParticles,
      screenShake: newShake,
    );

    if (!_checkObjectiveProgress()) notifyListeners();
  }

  List<FallingWordObject> _generateInitialWords() {
    final initial = <FallingWordObject>[];
    final heights = [170.0, 95.0, 28.0];
    final flags = [true, false, true];
    for (var i = 0; i < flags.length; i++) {
      final word = _spawnWord(initial, forceCorrect: flags[i], startY: heights[i]);
      if (word != null) initial.add(word);
    }
    return initial;
  }

  FallingWordObject? _spawnWord(
    List<FallingWordObject> activeWords, {
    bool? forceCorrect,
    double startY = -32.0,
  }) {
    final isCorrect =
        forceCorrect ?? (_random.nextDouble() < state.difficulty.correctRatio);
    final visible = {
      for (final word in activeWords)
        if (!word.isTapped) word.text,
    };
    final pool = (isCorrect ? state.level.correctWords : state.level.distractorWords)
        .where((word) => !visible.contains(word))
        .toList();
    if (pool.isEmpty) return null;

    final fresh = pool.where((word) => !_recentWords.contains(word)).toList();
    final choicePool = fresh.isNotEmpty ? fresh : pool;
    final text = choicePool[_random.nextInt(choicePool.length)];
    _recentWords.add(text);
    if (_recentWords.length > 8) _recentWords.removeAt(0);

    const lanes = 3;
    final laneIndex = _nextLane % lanes;
    _nextLane++;
    final laneWidth = viewportSize.width / (lanes + 1);
    final laneX = (laneIndex + 1) * laneWidth;
    final width = _tileWidth(text);
    _objectIdCounter++;

    return FallingWordObject(
      id: 'word_$_objectIdCounter',
      text: text,
      isCorrect: isCorrect,
      x: _tileCenter(laneX, width),
      y: startY,
      speed: state.difficulty.baseSpeed + (_random.nextDouble() * 14.0 - 7.0),
      baseLaneX: laneX,
      swayAmplitude: 5.0 + _random.nextDouble() * 3.0,
      swaySpeed: 1.5 + _random.nextDouble() * 0.8,
      swayTime: _random.nextDouble() * 2 * math.pi,
      width: width,
      height: WordTileTypography.height,
    );
  }

  double _tileWidth(String text) => math.min(
    math.max(
      58.0,
      _labelWidths.putIfAbsent(
        text,
        () => WordTileTypography.measureWidth(
          text,
          scaler: _tileTextScaler,
          boldText: _tileBoldText,
        ),
      ),
    ),
    viewportSize.width - 2 * WordTileTypography.edgeInset,
  );

  double _tileCenter(double center, double width) {
    final inset = width / 2 + WordTileTypography.edgeInset;
    return center.clamp(inset, viewportSize.width - inset);
  }

  void handleTapWord(FallingWordObject word) {
    if (state.status != GameStatus.playing ||
        word.isTapped ||
        !state.activeWords.contains(word)) {
      return;
    }

    word.isTapped = true;
    if (word.isCorrect) {
      final addedScore = 10 * state.combo;
      final nextCombo = state.combo + 1;
      audioService.playCorrectTap();
      if (nextCombo - 1 == 5 || nextCombo - 1 == 10) {
        audioService.playCombo();
      }
      _spawnCorrectParticles(word.x, word.y, addedScore);
      state = state.copyWith(
        score: state.score + addedScore,
        combo: nextCombo,
        maxCombo: math.max(state.maxCombo, nextCombo),
        wordsCaught: state.wordsCaught + 1,
        correctTaps: state.correctTaps + 1,
      );
      if (_checkObjectiveProgress()) return;
    } else {
      word.isWrongTap = true;
      final newLives = math.max(0, state.lives - 1);
      audioService.playWrongTap();
      _spawnWrongParticles(word.x, word.y);
      state = state.copyWith(
        lives: newLives,
        combo: 1,
        wrongTaps: state.wrongTaps + 1,
        screenShake: 0.8,
      );
      if (newLives <= 0) {
        _triggerGameOver();
        return;
      }
    }
    notifyListeners();
  }

  bool _checkObjectiveProgress({bool timeExpired = false}) {
    if (state.status != GameStatus.playing || state.lives <= 0) return false;
    final target = state.level.objectiveValue;
    final reached = switch (state.level.objectiveType) {
      GameObjectiveType.catchWords => state.wordsCaught >= target,
      GameObjectiveType.reachScore => state.score >= target,
      GameObjectiveType.surviveTime => timeExpired,
      GameObjectiveType.comboStreak => state.combo >= target,
    };
    if (reached) _triggerVictory();
    return reached;
  }

  void _triggerVictory() {
    final acc = state.accuracy;
    final stars = acc >= 90.0 && state.lives == state.level.initialLives
        ? 3
        : acc >= 75.0 && state.lives >= 2
        ? 2
        : 1;
    audioService.playLevelWon();
    state = state.copyWith(
      status: GameStatus.won,
      starsEarned: stars,
      timeRemaining: math.max(0, state.timeRemaining),
    );
    notifyListeners();
  }

  void _triggerGameOver() {
    audioService.playGameOver();
    state = state.copyWith(status: GameStatus.gameOver);
    notifyListeners();
  }

  void pauseGame() {
    if (state.status == GameStatus.playing ||
        state.status == GameStatus.countdown) {
      _statusBeforePause = state.status;
      audioService.pauseMusic();
      state = state.copyWith(status: GameStatus.paused);
      notifyListeners();
    }
  }

  void resumeGame() {
    if (state.status == GameStatus.paused) {
      if (_statusBeforePause == GameStatus.playing) audioService.resumeMusic();
      state = state.copyWith(status: _statusBeforePause);
      notifyListeners();
    }
  }

  void restartGame() {
    audioService.stopMusic();
    _disposeParticles();
    _lastCountdownSecond = 2;
    _spawnTimerMs = 0;
    _recentWords.clear();
    _nextLane = 0;
    state = _initialState().copyWith(countdownSeconds: 1.8);
    notifyListeners();
  }

  void _spawnCorrectParticles(double x, double y, int addedScore) {
    final list = List<GameParticle>.from(state.activeParticles)
      ..add(
        GameParticle(
          x: x,
          y: y - 18,
          vx: 0,
          vy: -72,
          color: const Color(0xFF28C962),
          size: 22.0,
          decayRate: 1.25,
          type: ParticleType.floatingText,
          text: '+$addedScore',
        ),
      )
      ..add(
        GameParticle(
          x: x,
          y: y,
          vx: 0,
          vy: 0,
          color: const Color(0xFF10B981),
          size: 26.0,
          decayRate: 3.0,
          type: ParticleType.burstCircle,
        ),
      );
    for (var i = 0; i < 8; i++) {
      final angle = i * 2 * math.pi / 8;
      list.add(
        GameParticle(
          x: x,
          y: y,
          vx: math.cos(angle) * 95.0,
          vy: math.sin(angle) * 95.0,
          color: i.isEven ? const Color(0xFFFBBF24) : const Color(0xFF34D399),
          size: 4.0,
          decayRate: 2.6,
          type: ParticleType.sparkle,
        ),
      );
    }
    _setParticles(list);
  }

  void _spawnWrongParticles(double x, double y) {
    final list = List<GameParticle>.from(state.activeParticles)
      ..add(
        GameParticle(
          x: x,
          y: y - 22,
          vx: 0,
          vy: -56,
          color: const Color(0xFFEF4444),
          size: 19.0,
          decayRate: 1.3,
          type: ParticleType.floatingText,
          text: '-1 LIFE',
        ),
      )
      ..add(
        GameParticle(
          x: x,
          y: y,
          vx: 0,
          vy: 0,
          color: const Color(0xFFEF4444),
          size: 30.0,
          decayRate: 3.0,
          type: ParticleType.shockwaveRing,
        ),
      );
    _setParticles(list);
  }

  void _spawnMissFeedback(double x, double y) {
    final list = List<GameParticle>.from(state.activeParticles)
      ..add(
        GameParticle(
          x: x,
          y: y - 18,
          vx: 0,
          vy: -44,
          color: const Color(0xFF94A3B8),
          size: 15.0,
          decayRate: 1.6,
          type: ParticleType.floatingText,
          text: 'MISSED',
        ),
      );
    _setParticles(list);
  }

  void _spawnBottomSplash(double x, double y) {
    final list = List<GameParticle>.from(state.activeParticles)
      ..add(
        GameParticle(
          x: x,
          y: y,
          vx: 0,
          vy: 0,
          color: Colors.white.withValues(alpha: 0.4),
          size: 14.0,
          decayRate: 3.5,
          type: ParticleType.burstCircle,
        ),
      );
    _setParticles(list);
  }

  void _setParticles(List<GameParticle> particles) {
    const capacity = 80;
    if (particles.length > capacity) {
      final excess = particles.length - capacity;
      for (var i = 0; i < excess; i++) {
        particles[i].dispose();
      }
      particles.removeRange(0, excess);
    }
    state = state.copyWith(activeParticles: particles);
  }

  @override
  void dispose() {
    _disposeParticles();
    super.dispose();
  }

  void _disposeParticles() {
    for (final particle in state.activeParticles) {
      particle.dispose();
    }
  }
}
