import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../core/constants/wr_theme.dart';

const _ink = Color(0xFF193247);
const _gold = Color(0xFFFFBD32);

class LevelMapScenery extends StatelessWidget {
  const LevelMapScenery({
    super.key,
    required this.motion,
    required this.scroll,
  });

  final Animation<double> motion;
  final ScrollController scroll;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: Stack(
          fit: StackFit.expand,
          children: [
            AnimatedBuilder(
              animation: scroll,
              child: const RepaintBoundary(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFF1D74DC),
                        Color(0xFF60B7FA),
                        Color(0xFF9EE1FF),
                        Color(0xFF7FD159),
                        Color(0xFF479D30),
                      ],
                      stops: [0.0, 0.35, 0.65, 0.68, 1.0],
                    ),
                  ),
                ),
              ),
              builder: (context, child) {
                final offset = scroll.hasClients && scroll.position.hasPixels
                    ? scroll.offset
                    : 0.0;
                return Transform.translate(
                  offset: Offset(0, -math.sin(offset / 320) * 8),
                  child: Transform.scale(scale: 1.025, child: child),
                );
              },
            ),
            for (final (alignment, phase) in const [
              (Alignment(-1.17, -.59), 0.0),
              (Alignment(1.15, -.64), 2.1),
            ])
              Align(
                alignment: alignment,
                child: AnimatedBuilder(
                  animation: motion,
                  child: const Opacity(
                    opacity: .72,
                    child: Icon(Icons.cloud_rounded, size: 108, color: Colors.white),
                  ),
                  builder: (context, child) => Transform.translate(
                    offset: Offset(
                      13 * math.sin(motion.value * 2 * math.pi + phase),
                      2 * math.cos(motion.value * 2 * math.pi + phase),
                    ),
                    child: child,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class LevelMapHeader extends StatelessWidget {
  const LevelMapHeader({
    super.key,
    required this.stars,
    required this.maximumStars,
    required this.onBack,
  });

  final int stars;
  final int maximumStars;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 50,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.centerLeft,
              children: [
                Positioned.fill(
                  right: 9,
                  child: CustomPaint(
                    painter: const _WoodPainter(
                      radius: 15,
                      light: Color(0xFFE09A42),
                      dark: Color(0xFF97551F),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(54, 0, 10, 0),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Level Map',
                          style: TextStyle(
                            color: const Color(0xFFFFFAEF),
                            fontSize: 25,
                            fontWeight: FontWeight.w900,
                            height: 1.05,
                            shadows: [
                              const Shadow(
                                color: Color(0xFF6B3113),
                                offset: Offset(0, 2),
                                blurRadius: 2,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: -5,
                  top: 1,
                  child: IgnorePointer(
                    child: Transform.rotate(
                      angle: 1.25,
                      child: const _MapImage('sprout', width: 31),
                    ),
                  ),
                ),
                Tooltip(
                  message: 'Back',
                  child: SizedBox.square(
                    dimension: 48,
                    child: _PressableMapItem(
                      onTap: onBack,
                      child: DecoratedBox(
                        decoration: _surface(
                          const [Color(0xFFFFE76A), Color(0xFFFFAE02)],
                          edge: const Color(0xFFA6500B),
                          border: const Color(0xFFFFECAC),
                          radius: 14,
                        ),
                        child: const Icon(
                          Icons.arrow_back_rounded,
                          color: _ink,
                          size: 27,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 11),
        Flexible(
          flex: 0,
          child: Semantics(
            label: '$stars of $maximumStars stars earned',
            excludeSemantics: true,
            child: DecoratedBox(
              decoration: _surface(
                const [Color(0xFF214D63), Color(0xFF102D42)],
                edge: const Color(0xFF132938),
                border: const Color(0xFFFFFEF0),
                radius: 24,
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(7, 2, 10, 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const _MapStar(earned: true, size: 27),
                    const SizedBox(width: 5),
                    Text(
                      '$stars / $maximumStars',
                      textScaler: MediaQuery.textScalerOf(context)
                          .clamp(maxScaleFactor: 1.35),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class LevelMapRangeTab extends StatelessWidget {
  const LevelMapRangeTab({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      child: _PressableMapItem(
        onTap: onTap,
        child: DecoratedBox(
          decoration: _surface(
            selected
                ? const [Color(0xFFFFDC47), Color(0xFFFFBB09)]
                : const [Color(0xFFFFFEF7), Color(0xFFF0EFE8)],
            edge: selected ? const Color(0xFFB96417) : const Color(0xFF627B83),
            border: selected
                ? const Color(0xFFFFED9D)
                : const Color(0xFFFFFEFA),
            radius: 21,
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LevelMapCard extends StatelessWidget {
  const LevelMapCard({
    super.key,
    required this.number,
    required this.category,
    required this.unlocked,
    required this.current,
    required this.stars,
    required this.motion,
    required this.onTap,
  });

  final int number;
  final String category;
  final bool unlocked;
  final bool current;
  final int stars;
  final Animation<double> motion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final categoryArt = switch (category) {
      'VEGETABLES' => 'carrots',
      'COLORS' => 'palette',
      'KITCHEN ITEMS' => 'pot',
      'FURNITURE' => 'chair',
      'CLOTHING' => 'shirt',
      'WEATHER TERMS' => 'weather',
      'FAMILY MEMBERS' => 'family',
      _ => null,
    };
    final ink = unlocked ? _ink : const Color(0xFFFAFCFF);
    return Semantics(
      button: true,
      onTap: onTap,
      excludeSemantics: true,
      label: [
        'Level $number, $category',
        if (!unlocked) 'locked',
        if (stars > 0) '$stars stars',
        if (current) 'current level',
      ].join(', '),
      child: _PressableMapItem(
        onTap: onTap,
        animate: unlocked,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            if (current)
              Positioned(
                top: 9,
                left: -1,
                right: -1,
                bottom: 2,
                child: AnimatedBuilder(
                  animation: motion,
                  builder: (_, _) {
                    final pulse =
                        .5 + .5 * math.sin(motion.value * math.pi * 20);
                    return DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFFE466)
                                .withValues(alpha: .33 + .28 * pulse),
                            blurRadius: 10 + 5 * pulse,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            Positioned.fill(
              top: 9,
              bottom: 5,
              child: DecoratedBox(
                decoration: _surface(
                  current
                      ? const [Color(0xFFFFE975), Color(0xFFFFCE28)]
                      : unlocked
                      ? const [Color(0xFFFFF8E4), Color(0xFFF6E5BA)]
                      : const [Color(0xFF667B87), Color(0xFF3B5267)],
                  edge: current
                      ? const Color(0xFFC27D12)
                      : unlocked
                      ? const Color(0xFF367619)
                      : const Color(0xFF203846),
                  border: unlocked
                      ? const Color(0xFFFFFCED)
                      : const Color(0xFF92A5AC),
                  radius: 17,
                ),
              ),
            ),
            if (unlocked)
              const Positioned(
                bottom: 0,
                left: -7,
                child: IgnorePointer(child: _MapImage('sprout', width: 38)),
              ),
            if (unlocked && categoryArt != null)
              Positioned(
                bottom: -1,
                right: -6,
                child: IgnorePointer(
                  child: _MapImage(categoryArt, width: current ? 53 : 44),
                ),
              ),
            Positioned(
              left: 5,
              top: 1,
              width: number > 9 ? 43 : 36,
              height: 30,
              child: CustomPaint(
                painter: const _WoodPainter(
                  radius: 10,
                  light: Color(0xFFE5A056),
                  dark: Color(0xFF9A5727),
                ),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '$number',
                      style: const TextStyle(
                        color: Color(0xFFFFF9EC),
                        height: 1,
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        shadows: [
                          Shadow(
                            color: Color(0xFF67391C),
                            offset: Offset(1, 1),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (current && stars == 0)
              Positioned(
                top: 2,
                right: 17,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: .9, end: 1),
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 280),
                  curve: Curves.easeOutCubic,
                  builder: (_, scale, child) =>
                      Transform.scale(scale: scale, child: child),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xFF7843B8),
                      borderRadius: BorderRadius.circular(6),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0xFF4B2878),
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 1,
                      ),
                      child: Text(
                        'Next',
                        textScaler: MediaQuery.textScalerOf(context)
                            .clamp(maxScaleFactor: 1.4),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ),
              )
            else if (unlocked)
              Positioned(
                top: 14,
                right: 11,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Row(
                      children: [
                        for (var i = 0; i < 3; i++)
                          if (i < stars &&
                              !MediaQuery.disableAnimationsOf(context))
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: .7, end: 1),
                              duration: Duration(milliseconds: 240 + i * 85),
                              curve: Curves.easeOutCubic,
                              builder: (_, scale, child) =>
                                  Transform.scale(scale: scale, child: child),
                              child: const _MapStar(earned: true, size: 17),
                            )
                          else
                            _MapStar(earned: i < stars, size: 17),
                      ],
                    ),
                    if (stars > 0)
                      Positioned(
                        top: -2,
                        left: 3,
                        child: AnimatedBuilder(
                          animation: motion,
                          child: const Icon(
                            Icons.auto_awesome,
                            color: Colors.white,
                            size: 10,
                          ),
                          builder: (_, child) {
                            final phase = (motion.value * 4 + number * .17) % 1;
                            return Opacity(
                              opacity: phase < .14
                                  ? math.sin(phase * math.pi / .14) * .72
                                  : 0,
                              child: child,
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            Positioned.fill(
              left: unlocked ? 24 : 46,
              right: !unlocked || categoryArt != null ? 37 : 24,
              top: unlocked ? 31 : 15,
              bottom: 8,
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 188),
                    child: Text(
                      category,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: TextStyle(
                        color: ink,
                        fontSize: 14,
                        height: 1.04,
                        fontWeight: FontWeight.w900,
                        shadows: unlocked
                            ? null
                            : const [
                                Shadow(
                                  color: Color(0xFF23394C),
                                  offset: Offset(0, 1),
                                ),
                              ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (!unlocked) ...[
              Positioned(
                left: 13,
                bottom: 8,
                child: categoryArt != null
                    ? _MapImage(categoryArt, width: 28)
                    : Icon(
                        category.contains('PLANT')
                            ? Icons.eco_rounded
                            : Icons.terrain_rounded,
                        size: 25,
                        color: const Color(0xFFCCDCE3),
                      ),
              ),
              const Positioned(
                right: 11,
                top: 22,
                child: Icon(
                  Icons.lock_rounded,
                  color: Color(0xFFF0F8FC),
                  size: 21,
                  shadows: [
                    Shadow(color: Color(0xFF1C3448), offset: Offset(0, 2)),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

BoxDecoration _surface(
  List<Color> colors, {
  required Color edge,
  required Color border,
  required double radius,
}) => BoxDecoration(
  gradient: LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: colors,
  ),
  borderRadius: BorderRadius.circular(radius),
  border: Border.all(color: border, width: 1.5),
  boxShadow: [
    BoxShadow(color: edge, offset: const Offset(0, 3)),
    const BoxShadow(
      color: Color(0x620E3019),
      offset: Offset(0, 6),
      blurRadius: 6,
    ),
  ],
);

class _MapImage extends StatelessWidget {
  const _MapImage(this.name, {required this.width});

  final String name;
  final double width;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (name) {
      'sprout' => (Icons.eco_rounded, const Color(0xFF4CAF2F)),
      'carrots' => (Icons.agriculture_rounded, const Color(0xFFEB7D1C)),
      'palette' => (Icons.palette_rounded, const Color(0xFF6B55E0)),
      'pot' => (Icons.soup_kitchen_rounded, const Color(0xFF8C5327)),
      'chair' => (Icons.chair_rounded, const Color(0xFF8A5A2F)),
      'shirt' => (Icons.checkroom_rounded, const Color(0xFF2D81D4)),
      'weather' => (Icons.wb_sunny_rounded, const Color(0xFFF3A712)),
      'family' => (Icons.groups_rounded, const Color(0xFF2E6E9E)),
      _ => (Icons.star_rounded, const Color(0xFFFFBD32)),
    };
    return ExcludeSemantics(
      child: Icon(icon, size: width * 0.72, color: color),
    );
  }
}

class _MapStar extends StatelessWidget {
  const _MapStar({required this.earned, required this.size});

  final bool earned;
  final double size;

  @override
  Widget build(BuildContext context) => Icon(
    Icons.star_rounded,
    size: size,
    color: earned ? _gold : const Color(0xFFACC0C8),
    shadows: [
      Shadow(
        color: earned ? const Color(0xFFA85E14) : const Color(0xFF647580),
        offset: const Offset(0, 1.5),
      ),
    ],
  );
}

class _PressableMapItem extends StatefulWidget {
  const _PressableMapItem({
    required this.child,
    required this.onTap,
    this.animate = true,
  });

  final Widget child;
  final VoidCallback onTap;
  final bool animate;

  @override
  State<_PressableMapItem> createState() => _PressableMapItemState();
}

class _PressableMapItemState extends State<_PressableMapItem> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final motion = widget.animate && !MediaQuery.disableAnimationsOf(context);
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        onTap: widget.onTap,
        onHighlightChanged: (pressed) {
          if (pressed && widget.animate && WRHaptics.enabledOf(context)) {
            HapticFeedback.selectionClick();
          }
          if (motion) setState(() => _pressed = pressed);
        },
        child: AnimatedScale(
          scale: motion && _pressed ? .978 : 1,
          duration: motion ? const Duration(milliseconds: 120) : Duration.zero,
          curve: Curves.easeOutCubic,
          child: widget.child,
        ),
      ),
    );
  }
}

class _WoodPainter extends CustomPainter {
  const _WoodPainter({
    required this.radius,
    required this.light,
    required this.dark,
  });

  final double radius;
  final Color light;
  final Color dark;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final wood = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    final brush = Paint()..color = const Color(0xFF704019);
    canvas.drawRRect(wood.shift(const Offset(0, 3)), brush);
    canvas.save();
    canvas.clipRRect(wood);
    brush.shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [light, dark],
    ).createShader(rect);
    canvas.drawRect(rect, brush);
    brush.shader = null;
    brush.color = const Color(0x4E6D371C);
    brush.style = PaintingStyle.stroke;
    for (final row in [.37, .73]) {
      final y = size.height * row;
      canvas.drawPath(
        Path()
          ..moveTo(0, y + 1)
          ..cubicTo(
            size.width * .3,
            y - 4,
            size.width * .73,
            y + 4,
            size.width,
            y,
          ),
        brush,
      );
    }
    canvas.restore();
    brush
      ..color = const Color(0xA8FFE0A5)
      ..strokeWidth = 1.3;
    canvas.drawRRect(wood.deflate(.65), brush);
  }

  @override
  bool shouldRepaint(_WoodPainter oldDelegate) =>
      radius != oldDelegate.radius ||
      light != oldDelegate.light ||
      dark != oldDelegate.dark;
}
