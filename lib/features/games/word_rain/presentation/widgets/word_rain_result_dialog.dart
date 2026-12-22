import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:wordsky_community_edition/core/constants/wr_theme.dart';

import '../../data/levels/word_rain_levels.dart';
import '../controllers/word_rain_controller.dart';

/// Compact level complete / game over dialog for the 5-level community edition.
class WordRainResultDialog extends StatefulWidget {
  final WordRainGameState gameState;
  final int previousBestScore;
  final VoidCallback onNextLevel;
  final VoidCallback onReplay;
  final VoidCallback onLevelSelect;
  final bool hasNextLevel;
  final bool allLevelsCompleted;
  final int? totalStars;
  final VoidCallback? onStarReveal;

  const WordRainResultDialog({
    super.key,
    required this.gameState,
    this.previousBestScore = 0,
    required this.onNextLevel,
    required this.onReplay,
    required this.onLevelSelect,
    required this.hasNextLevel,
    this.allLevelsCompleted = false,
    this.totalStars,
    this.onStarReveal,
  });

  @override
  State<WordRainResultDialog> createState() => _WordRainResultDialogState();
}

class _WordRainResultDialogState extends State<WordRainResultDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _starCtrl;
  int _revealedStars = 0;

  @override
  void initState() {
    super.initState();
    _starCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..addListener(_checkStarSounds);
  }

  void _checkStarSounds() {
    if (widget.gameState.status != GameStatus.won) return;
    var count = 0;
    for (var i = 0; i < widget.gameState.starsEarned; i++) {
      if (_starCtrl.value >= i * 0.25) count++;
    }
    if (count > _revealedStars) {
      _revealedStars = count;
      widget.onStarReveal?.call();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.gameState.status != GameStatus.won) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _starCtrl.value = 1;
    } else if (_starCtrl.value == 0 && !_starCtrl.isAnimating) {
      _starCtrl.forward();
    }
  }

  @override
  void dispose() {
    _starCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isWon = widget.gameState.status == GameStatus.won;
    final bestScore = isWon
        ? math.max(widget.previousBestScore, widget.gameState.score)
        : widget.previousBestScore;
    final isNewBest =
        isWon &&
        widget.gameState.score > widget.previousBestScore &&
        widget.gameState.score > 0;
    const maxStars = WordRainLevels.count * 3;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Container(
        padding: const EdgeInsets.fromLTRB(22.0, 24.0, 22.0, 20.0),
        decoration: WRTheme.cardDecoration(radius: 26.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isWon)
              AnimatedBuilder(
                animation: _starCtrl,
                builder: (context, _) => Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(3, (index) {
                    final earned = index < widget.gameState.starsEarned;
                    final start = index * 0.25;
                    final end = (start + 0.38).clamp(0.0, 1.0);
                    final t = Interval(
                      start,
                      end,
                      curve: Curves.easeOutBack,
                    ).transform(_starCtrl.value);
                    final revealed = earned && t > 0;
                    return Padding(
                      padding: EdgeInsets.only(
                        left: 4.0,
                        right: 4.0,
                        top: index == 1 ? 0.0 : 8.0,
                      ),
                      child: Transform.scale(
                        scale: revealed ? (0.7 + 0.3 * t) : 1.0,
                        child: Icon(
                          revealed
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          size: index == 1 ? 48.0 : 38.0,
                          color: revealed ? WRTheme.gold : WRTheme.lockedInk,
                        ),
                      ),
                    );
                  }),
                ),
              )
            else
              Container(
                width: 60.0,
                height: 60.0,
                decoration: BoxDecoration(
                  color: WRTheme.red.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.heart_broken_rounded,
                  color: WRTheme.red,
                  size: 32.0,
                ),
              ),
            const SizedBox(height: 14.0),
            Text(
              isWon ? 'Level Complete!' : 'Game Over',
              style: TextStyle(
                color: isWon ? WRTheme.navy : WRTheme.red,
                fontSize: 24.0,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 4.0),
            Text(
              isWon
                  ? 'Level ${widget.gameState.level.levelNumber} • ${widget.gameState.level.targetCategory}'
                  : (widget.gameState.lives <= 0
                        ? 'Out of lives. Try again?'
                        : 'Time ran out. Try again?'),
              textAlign: TextAlign.center,
              style: WRTheme.body,
            ),
            if (widget.allLevelsCompleted) ...[
              const SizedBox(height: 8),
              Text(
                'All ${WordRainLevels.count} Levels Complete!',
                textAlign: TextAlign.center,
                style: WRTheme.titleMedium.copyWith(
                  color: const Color(0xFFB56606),
                  fontWeight: FontWeight.w900,
                ),
              ),
              if (widget.totalStars case final total?)
                Text(
                  '$total / $maxStars stars earned',
                  style: WRTheme.body.copyWith(
                    color: const Color(0xFF1A5D4E),
                    fontWeight: FontWeight.w800,
                  ),
                ),
            ],
            const SizedBox(height: 16.0),
            Container(
              padding: const EdgeInsets.all(14.0),
              decoration: BoxDecoration(
                color: WRTheme.surfaceAlt,
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(color: WRTheme.border),
              ),
              child: Column(
                children: [
                  _ResultStatRow(
                    label: 'Final Score',
                    value: '${widget.gameState.score}',
                    valueColor: WRTheme.navy,
                    badge: isNewBest ? 'Best!' : null,
                  ),
                  if (bestScore > 0) ...[
                    const Divider(color: WRTheme.border, height: 14.0),
                    _ResultStatRow(
                      label: 'Best Score',
                      value: '$bestScore',
                      valueColor: WRTheme.goldLip,
                    ),
                  ],
                  const Divider(color: WRTheme.border, height: 14.0),
                  _ResultStatRow(
                    label: 'Tap Accuracy',
                    value: widget.gameState.tapCount == 0
                        ? 'No word taps'
                        : '${widget.gameState.tapAccuracy.toStringAsFixed(0)}%',
                    valueColor: WRTheme.greenLip,
                  ),
                  const Divider(color: WRTheme.border, height: 14.0),
                  _ResultStatRow(
                    label: 'Best Streak',
                    value: '${widget.gameState.bestStreak}',
                    valueColor: WRTheme.skyBlueLip,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18.0),
            if (isWon) ...[
              if (widget.hasNextLevel) ...[
                WRTactileButton(
                  height: 52.0,
                  color: WRTheme.orange,
                  lipColor: WRTheme.orangeLip,
                  onTap: widget.onNextLevel,
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Next Level'),
                      SizedBox(width: 6.0),
                      Icon(Icons.arrow_forward_rounded, size: 20.0),
                    ],
                  ),
                ),
                const SizedBox(height: 10.0),
              ],
              Row(
                children: [
                  Expanded(
                    child: WRTactileButton(
                      height: 46.0,
                      color: WRTheme.skyBlue,
                      lipColor: WRTheme.skyBlueLip,
                      onTap: widget.onReplay,
                      child: const Text('Replay'),
                    ),
                  ),
                  const SizedBox(width: 10.0),
                  Expanded(
                    child: WRTactileButton(
                      height: 46.0,
                      color: WRTheme.surfaceAlt,
                      lipColor: WRTheme.surfaceLip,
                      foregroundColor: WRTheme.navy,
                      onTap: widget.onLevelSelect,
                      child: const Text('Levels'),
                    ),
                  ),
                ],
              ),
            ] else ...[
              WRTactileButton(
                height: 52.0,
                color: WRTheme.orange,
                lipColor: WRTheme.orangeLip,
                onTap: widget.onReplay,
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.refresh_rounded, size: 20.0),
                    SizedBox(width: 6.0),
                    Text('Retry'),
                  ],
                ),
              ),
              const SizedBox(height: 10.0),
              WRTactileButton(
                height: 46.0,
                color: WRTheme.surfaceAlt,
                lipColor: WRTheme.surfaceLip,
                foregroundColor: WRTheme.navy,
                onTap: widget.onLevelSelect,
                child: const Text('Return to Levels'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ResultStatRow extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final String? badge;

  const _ResultStatRow({
    required this.label,
    required this.value,
    required this.valueColor,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label, style: WRTheme.body)),
        const SizedBox(width: 4),
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontSize: 15.0,
            fontWeight: FontWeight.w900,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        if (badge case final badge?)
          Padding(
            padding: const EdgeInsets.only(left: 6),
            child: Text(
              badge,
              style: WRTheme.caption.copyWith(fontWeight: FontWeight.w900),
            ),
          ),
      ],
    );
  }
}
