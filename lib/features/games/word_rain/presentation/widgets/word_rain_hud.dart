import 'package:flutter/material.dart';

import '../../domain/enums/game_objective_type.dart';
import '../controllers/word_rain_controller.dart';
import 'arcade_heart.dart';

const _gold = Color(0xFFFFD860);
const _goldLight = Color(0xFFFFF3B4);
const _goldDeep = Color(0xFFE79A14);
const _hudText = Color(0xFFF2F8FF);

class WordRainHud extends StatelessWidget {
  const WordRainHud({
    super.key,
    required this.gameState,
    required this.onPause,
  });

  final WordRainGameState gameState;
  final VoidCallback onPause;

  @override
  Widget build(BuildContext context) {
    final seconds = gameState.timeRemaining.ceil();
    final motion = !MediaQuery.disableAnimationsOf(context);
    final warnTime = seconds <= 10 && seconds > 5;
    final lowTime = seconds <= 5;
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1F4F84), Color(0xFF11355E), Color(0xFF0A2444)],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        border: Border(
          bottom: BorderSide(color: Color(0xFF66A4D6), width: 2.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x66061A33),
            offset: Offset(0, 4),
            blurRadius: 8,
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const _WordMedal(),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ShaderMask(
                          blendMode: BlendMode.srcIn,
                          shaderCallback: (bounds) => const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [_goldLight, _gold, _goldDeep],
                            stops: [0.0, 0.52, 1.0],
                          ).createShader(bounds),
                          child: Text(
                            gameState.level.targetCategory,
                            maxLines: 2,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              height: 1.04,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.25,
                              shadows: [
                                Shadow(
                                  color: Color(0xFF071A32),
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          gameState.level.playInstruction,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: _hudText,
                            fontSize: 12.5,
                            height: 1.15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _PauseButton(onPause: onPause),
                ],
              ),
              const SizedBox(height: 7),
              LayoutBuilder(
                builder: (context, constraints) {
                  final wide =
                      constraints.maxWidth >= 340 &&
                      MediaQuery.textScalerOf(context).scale(16) <= 20;
                  final score = _HudPocket(
                    child: _Stat(
                      label: 'Score',
                      value: '${gameState.score}',
                      icon: Icons.bolt_rounded,
                      color: _gold,
                    ),
                  );
                  final combo = _HudPocket(
                    child: _Stat(
                      label: 'Combo',
                      value: '×${gameState.combo}',
                      color: gameState.combo > 1 ? _gold : _hudText,
                    ),
                  );
                  final hearts = _HudPocket(
                    danger: gameState.lives <= 1,
                    child: Semantics(
                      label:
                          '${gameState.lives} of ${gameState.level.initialLives} lives remaining',
                      excludeSemantics: true,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (
                              var i = 0;
                              i < gameState.level.initialLives;
                              i++
                            )
                              LivesHeart(
                                key: ValueKey(i),
                                filled: i < gameState.lives,
                                lowLifePulse:
                                    motion && i == 0 && gameState.lives == 1,
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                  final timer = _HudPocket(
                    danger: lowTime,
                    highlight: warnTime ? const Color(0xFFFFB24D) : null,
                    child: _Stat(
                      label: 'Time remaining',
                      value: '${seconds}s',
                      icon: Icons.timer_rounded,
                      color: lowTime
                          ? const Color(0xFFFF9A8B)
                          : warnTime
                          ? const Color(0xFFFFD18A)
                          : _hudText,
                    ),
                  );
                  if (wide) {
                    return Row(
                      children: [
                        Expanded(flex: 20, child: score),
                        const SizedBox(width: 5),
                        Expanded(flex: 16, child: combo),
                        const SizedBox(width: 5),
                        Expanded(flex: 37, child: hearts),
                        const SizedBox(width: 5),
                        Expanded(flex: 25, child: timer),
                      ],
                    );
                  }
                  return Column(
                    children: [
                      Row(
                        children: [
                          Expanded(child: score),
                          const SizedBox(width: 5),
                          Expanded(child: combo),
                          const SizedBox(width: 5),
                          Expanded(child: timer),
                        ],
                      ),
                      const SizedBox(height: 5),
                      hearts,
                    ],
                  );
                },
              ),
              const SizedBox(height: 7),
              _ObjectiveBarRow(gameState: gameState, motion: motion),
            ],
          ),
        ),
      ),
    );
  }
}

class _ObjectiveBarRow extends StatelessWidget {
  const _ObjectiveBarRow({required this.gameState, required this.motion});
  final WordRainGameState gameState;
  final bool motion;

  @override
  Widget build(BuildContext context) {
    final level = gameState.level;
    final target = level.objectiveValue;
    final isScore = level.objectiveType == GameObjectiveType.reachScore;
    final current = isScore ? gameState.score : gameState.wordsCaught;
    final clamped = current > target ? target : current;
    final label = isScore ? 'Score ' : 'Catch ';
    final suffix = isScore ? '' : ' Words';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFF0A223E),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF3E6C96), width: 1.2),
      ),
      child: Row(
        children: [
          const Icon(Icons.adjust_rounded, size: 18, color: Color(0xFFFF6D5A)),
          const SizedBox(width: 6),
          RichText(
            maxLines: 1,
            text: TextSpan(
              style: const TextStyle(
                fontFamily: 'Nunito',
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: _hudText,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
              children: [
                TextSpan(text: label),
                TextSpan(
                  text: '$clamped / $target',
                  style: const TextStyle(
                    color: _gold,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                if (suffix.isNotEmpty) TextSpan(text: suffix),
              ],
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Semantics(
              label: 'Level objective progress',
              value: '$clamped of $target',
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: gameState.progressPercentage),
                duration: motion
                    ? const Duration(milliseconds: 220)
                    : Duration.zero,
                curve: Curves.easeOutCubic,
                builder: (_, fill, _) => SizedBox(
                  height: 11,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xFF173A5C),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFF355F88)),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(7),
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: fill.clamp(0.0, 1.0),
                        child: const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [_goldLight, _gold, _goldDeep],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WordMedal extends StatelessWidget {
  const _WordMedal();

  @override
  Widget build(BuildContext context) => const ExcludeSemantics(
    child: SizedBox.square(
      dimension: 35,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Color(0xFF113455),
          shape: BoxShape.circle,
          border: Border.fromBorderSide(BorderSide(color: Color(0xFF6792BA))),
        ),
        child: Icon(Icons.auto_awesome_rounded, color: _gold, size: 19),
      ),
    ),
  );
}

class _PauseButton extends StatelessWidget {
  const _PauseButton({required this.onPause});
  final VoidCallback onPause;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 48,
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF477BB1), Color(0xFF1B426E)],
        ),
        border: Border.all(color: _gold, width: 1.6),
        borderRadius: BorderRadius.circular(15),
        boxShadow: const [
          BoxShadow(color: Color(0xFF0B2037), offset: Offset(0, 3)),
        ],
      ),
      child: IconButton(
        tooltip: 'Pause',
        color: _hudText,
        onPressed: onPause,
        icon: const Icon(Icons.pause_rounded, size: 27),
      ),
    ),
  );
}

class _HudPocket extends StatelessWidget {
  const _HudPocket({required this.child, this.danger = false, this.highlight});
  final Widget child;
  final bool danger;
  final Color? highlight;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 36,
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: danger
              ? const [Color(0xFF532C3F), Color(0xFF361C2C)]
              : const [Color(0xFF19426F), Color(0xFF0C2645)],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color:
              highlight ??
              (danger ? const Color(0xFFE0767B) : const Color(0xFF4F7FA8)),
          width: highlight != null ? 1.8 : 1.1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
        child: Center(child: child),
      ),
    ),
  );
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.value,
    required this.color,
    this.icon,
  });

  final String label;
  final String value;
  final IconData? icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      value: value,
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon case final icon?) ...[
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 3),
            ],
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 16,
                height: 1.0,
                fontWeight: FontWeight.w900,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
