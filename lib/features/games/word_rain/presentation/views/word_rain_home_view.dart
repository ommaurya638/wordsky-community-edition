import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:wordsky_community_edition/core/constants/wr_theme.dart';
import 'package:wordsky_community_edition/routes/route_paths.dart';

import '../../data/levels/word_rain_levels.dart';
import '../audio/word_rain_audio_service.dart';
import '../controllers/word_rain_progress_controller.dart';
import '../widgets/word_rain_home_scenery.dart';
import '../widgets/word_sky_rush_exit_dialog.dart';
import 'word_rain_settings_sheet.dart';

class WordRainHomeView extends ConsumerStatefulWidget {
  const WordRainHomeView({super.key});

  @override
  ConsumerState<WordRainHomeView> createState() => _WordRainHomeViewState();
}

class _WordRainHomeViewState extends ConsumerState<WordRainHomeView>
    with TickerProviderStateMixin {
  late final WordRainAudioService _uiAudio;
  late final AppLifecycleListener _lifecycle;
  late final AnimationController _ambient;
  late final AnimationController _entrance;
  bool _visible = false;
  bool _foreground = true;
  bool _reducedMotion = false;
  bool _exitDialogOpen = false;

  @override
  void initState() {
    super.initState();
    _ambient = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 56),
    );
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    final progress = ref.read(wordRainProgressProvider);
    _uiAudio = WordRainAudioService(
      sfxEnabled: progress.soundSfxEnabled,
      musicEnabled: progress.musicEnabled,
    );
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        _foreground = state == AppLifecycleState.resumed;
        _uiAudio.setEffectsSuspended(!_foreground);
        _updateMotion();
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reducedMotion = MediaQuery.disableAnimationsOf(context);
    _visible =
        ModalRoute.isCurrentOf(context) != false &&
        TickerMode.valuesOf(context).enabled;
    _updateMotion();
  }

  void _updateMotion() {
    if (_reducedMotion) _entrance.value = 1;
    if (!_foreground || !_visible || _reducedMotion) {
      _ambient.stop(canceled: false);
      _entrance.stop(canceled: false);
      return;
    }
    if (!_ambient.isAnimating) _ambient.repeat();
    if (!_entrance.isCompleted && !_entrance.isAnimating) _entrance.forward();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _ambient.dispose();
    _entrance.dispose();
    _uiAudio.dispose();
    super.dispose();
  }

  void _playClickIfEnabled() {
    final sfx = ref.read(wordRainProgressProvider).soundSfxEnabled;
    _uiAudio.sfxEnabled = sfx;
    if (sfx) _uiAudio.playButtonClick();
  }

  void _confirmExitGame() {
    if (_exitDialogOpen || !mounted) return;
    if (ModalRoute.isCurrentOf(context) == false) return;
    _exitDialogOpen = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        if (!mounted || ModalRoute.isCurrentOf(context) == false) return;
        final shouldExit = await showDialog<bool>(
          context: context,
          barrierDismissible: true,
          builder: (ctx) => WordSkyRushExitDialog(
            onKeepPlaying: () => Navigator.of(ctx).pop(false),
            onExit: () => Navigator.of(ctx).pop(true),
          ),
        );
        if (shouldExit == true && mounted) {
          SystemNavigator.pop();
        }
      } finally {
        _exitDialogOpen = false;
      }
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) {
    final progress = ref.watch(wordRainProgressProvider);
    final controller = ref.read(wordRainProgressProvider.notifier);
    final level = progress.highestUnlockedLevel.clamp(1, WordRainLevels.count);
    final isNewPlayer =
        level == 1 &&
        progress.totalStarsEarned == 0 &&
        progress.getHighScoreForLevel(1) == 0;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final motion = _reducedMotion ? kAlwaysDismissedAnimation : _ambient;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _confirmExitGame();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: WRTheme.skyBottom,
          extendBody: true,
          body: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(
                color: const Color(0xFF145BAE),
                child: WordRainHomeScenery(motion: motion),
              ),
              SafeArea(
                child: LayoutBuilder(
                  builder: (context, viewport) {
                    final maxH = viewport.maxHeight;
                    final maxW = viewport.maxWidth;
                    final width = math.min(maxW, 470.0);
                    final needsScrollFallback =
                        maxH < 480 || maxW < 300 || textScale > 1.25;
                    final compact = maxH < 660;
                    final gapScale = ((maxH - 500) / 280.0).clamp(0.0, 1.0);
                    final mark = math.min(
                      width * (compact ? 0.62 : 0.72),
                      maxH * 0.36,
                    );

                    final topBar = Center(
                      child: SizedBox(
                        width: math.max(0, width - 28),
                        child: Row(
                          children: [
                            Flexible(
                              child: _StarsBadge(
                                stars: progress.totalStarsEarned,
                              ),
                            ),
                            const Spacer(),
                            _MenuControl(
                              icon: progress.soundSfxEnabled
                                  ? Icons.volume_up_rounded
                                  : Icons.volume_off_rounded,
                              label: 'Sound Effects',
                              selected: progress.soundSfxEnabled,
                              onTap: controller.toggleSfx,
                            ),
                            const SizedBox(width: 6),
                            _MenuControl(
                              icon: progress.musicEnabled
                                  ? Icons.music_note_rounded
                                  : Icons.music_off_rounded,
                              label: 'Music',
                              selected: progress.musicEnabled,
                              onTap: controller.toggleMusic,
                            ),
                            const SizedBox(width: 6),
                            _MenuControl(
                              icon: Icons.settings_rounded,
                              label: 'Settings',
                              onTap: () {
                                _playClickIfEnabled();
                                _showSettings(context);
                              },
                            ),
                          ],
                        ),
                      ),
                    );

                    final logoWidget = Center(
                      child: WordRainHomeTitle(width: mark, motion: motion),
                    );

                    final progressCard = _appear(
                      start: 0,
                      child: SizedBox(
                        width: width * .76,
                        child: _LevelProgress(
                          level: level,
                          category: WordRainLevels.categoryForLevel(level),
                          compact: compact,
                        ),
                      ),
                    );

                    final playBtn = _appear(
                      start: .18,
                      child: SizedBox(
                        width: width * .77,
                        child: _MenuAction(
                          icon: Icons.play_arrow_rounded,
                          label: isNewPlayer
                              ? 'Play'
                              : 'Continue  •  Level $level',
                          primary: true,
                          compact: compact,
                          onTap: () {
                            _playClickIfEnabled();
                            context.push(
                              '${RoutePaths.wordRainGame}?level=$level',
                            );
                          },
                        ),
                      ),
                    );

                    final levelsBtn = _appear(
                      start: .30,
                      child: SizedBox(
                        width: width * .62,
                        child: _MenuAction(
                          icon: Icons.grid_view_rounded,
                          label: 'Levels',
                          compact: compact,
                          onTap: () {
                            _playClickIfEnabled();
                            context.push(RoutePaths.wordRainLevels);
                          },
                        ),
                      ),
                    );

                    if (needsScrollFallback) {
                      return SingleChildScrollView(
                        physics: const ClampingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(14, 7, 14, 24),
                        child: Column(
                          children: [
                            topBar,
                            const SizedBox(height: 18),
                            logoWidget,
                            const SizedBox(height: 18),
                            progressCard,
                            const SizedBox(height: 16),
                            playBtn,
                            const SizedBox(height: 12),
                            levelsBtn,
                          ],
                        ),
                      );
                    }

                    return Padding(
                      padding: EdgeInsets.fromLTRB(
                        14,
                        compact ? 6 : 10,
                        14,
                        16 + gapScale * 18,
                      ),
                      child: Column(
                        children: [
                          topBar,
                          const Spacer(flex: 3),
                          logoWidget,
                          const Spacer(flex: 4),
                          progressCard,
                          SizedBox(height: 14 + gapScale * 12),
                          playBtn,
                          SizedBox(height: 10 + gapScale * 6),
                          levelsBtn,
                          const Spacer(flex: 5),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _appear({required double start, required Widget child}) {
    if (_reducedMotion) return Center(child: child);
    final visibility = _entrance.drive(
      CurveTween(curve: Interval(start, 1, curve: Curves.easeOutCubic)),
    );
    return Center(
      child: FadeTransition(
        opacity: visibility,
        alwaysIncludeSemantics: true,
        child: SlideTransition(
          position: visibility.drive(
            Tween(begin: const Offset(0, .08), end: Offset.zero),
          ),
          child: child,
        ),
      ),
    );
  }

  void _showSettings(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 520),
      isScrollControlled: true,
      useSafeArea: true,
      sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : null,
      builder: (_) => const WordRainSettingsSheet(),
    );
  }
}

const _goldBorder = Color(0xFFFFDE91);
const _goldIcon = Color(0xFFFFCF59);
const _blueFace = [Color(0xFF167BC3), Color(0xFF104477), Color(0xFF072950)];
const _blueEdge = Color(0xFF07234B);

class _StarsBadge extends StatelessWidget {
  const _StarsBadge({required this.stars});
  final int stars;

  @override
  Widget build(BuildContext context) {
    const maxStars = WordRainLevels.count * 3;
    return Semantics(
      label: '$stars of $maxStars stars earned',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(6, 3, 11, 3),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF2A4D78), Color(0xFF141C3F)],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: _goldBorder, width: 1.6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star_rounded, color: _goldIcon, size: 25),
            const SizedBox(width: 4),
            Text(
              '$stars / $maxStars',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w900,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuControl extends StatelessWidget {
  const _MenuControl({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool? selected;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    child: Semantics(
      toggled: selected,
      child: SizedBox.square(
        dimension: 48,
        child: _MenuButton(
          colors: _blueFace,
          edge: _blueEdge,
          border: _goldBorder,
          radius: 15,
          onTap: onTap,
          child: Icon(
            icon,
            color: selected == false ? const Color(0xFFE7D6AE) : _goldIcon,
            size: 23,
          ),
        ),
      ),
    ),
  );
}

class _LevelProgress extends StatelessWidget {
  const _LevelProgress({
    required this.level,
    required this.category,
    this.compact = false,
  });

  final int level;
  final String category;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    const count = WordRainLevels.count;
    final categoryLabel = category
        .split(' ')
        .map((w) => w.isEmpty ? w : w[0] + w.substring(1).toLowerCase())
        .join(' ');
    return Container(
      padding: EdgeInsets.fromLTRB(
        14,
        compact ? 10 : 14,
        14,
        compact ? 11 : 15,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFF7E8), Color(0xFFFFE7C1), Color(0xFFFFF3DE)],
        ),
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: const Color(0xFFFFFCED), width: 2),
        boxShadow: const [
          BoxShadow(color: Color(0x9F9B591F), offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Level $level of $count',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF114578),
              fontSize: 14,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            categoryLabel,
            textAlign: TextAlign.center,
            style: WRTheme.titleLarge.copyWith(height: 1.12),
          ),
          const SizedBox(height: 10),
          ExcludeSemantics(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: level / count,
                minHeight: 8,
                color: const Color(0xFF33A321),
                backgroundColor: const Color(0xFFD3C5B3),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuAction extends StatelessWidget {
  const _MenuAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.primary = false,
    this.compact = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool primary;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final foreground = primary ? const Color(0xFF602607) : Colors.white;
    return _MenuButton(
      colors: primary
          ? const [Color(0xFFFFEB76), Color(0xFFFFBD1E), Color(0xFFFF9807)]
          : const [Color(0xFF2AAAF3), Color(0xFF0076CE), Color(0xFF064C9F)],
      edge: primary ? const Color(0xFFB85B04) : _blueEdge,
      border: primary ? const Color(0xFFFFF1B0) : const Color(0xFFE9F7FF),
      radius: 28,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: primary ? (compact ? 48 : 54) : (compact ? 44 : 48),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: primary ? 25 : 21, color: foreground),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: foreground,
                    fontSize: primary ? 17 : 16,
                    fontWeight: FontWeight.w900,
                    height: 1.12,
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

class _MenuButton extends StatefulWidget {
  const _MenuButton({
    required this.colors,
    required this.edge,
    required this.border,
    required this.radius,
    required this.onTap,
    required this.child,
  });

  final List<Color> colors;
  final Color edge;
  final Color border;
  final double radius;
  final VoidCallback onTap;
  final Widget child;

  @override
  State<_MenuButton> createState() => _MenuButtonState();
}

class _MenuButtonState extends State<_MenuButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: () {
        if (WRHaptics.enabledOf(context)) HapticFeedback.selectionClick();
        widget.onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        transform: Matrix4.translationValues(0, _pressed ? 2 : 0, 0),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: widget.colors,
          ),
          borderRadius: BorderRadius.circular(widget.radius),
          border: Border.all(color: widget.border, width: 1.7),
          boxShadow: [
            BoxShadow(color: widget.edge, offset: Offset(0, _pressed ? 1 : 4)),
          ],
        ),
        child: widget.child,
      ),
    );
  }
}
