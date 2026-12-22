import 'dart:math' as math;

import 'package:flutter/material.dart';

class WordRainHomeScenery extends StatelessWidget {
  const WordRainHomeScenery({super.key, required this.motion});

  final Animation<double> motion;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = math.min(
              constraints.maxWidth,
              constraints.maxHeight * .72,
            );
            return Stack(
              fit: StackFit.expand,
              children: [
                const RepaintBoundary(
                  child: CustomPaint(painter: _VectorMeadowBackdropPainter()),
                ),
                Align(
                  alignment: const Alignment(-.96, .16),
                  child: FadeTransition(
                    opacity: motion.drive(
                      TweenSequence<double>([
                        TweenSequenceItem(
                          tween: ConstantTween(.08),
                          weight: 63,
                        ),
                        TweenSequenceItem(
                          tween: Tween(begin: .08, end: .42),
                          weight: 12,
                        ),
                        TweenSequenceItem(
                          tween: Tween(begin: .42, end: .08),
                          weight: 15,
                        ),
                        TweenSequenceItem(
                          tween: ConstantTween(.08),
                          weight: 10,
                        ),
                      ]),
                    ),
                    child: SizedBox.square(
                      dimension: width * .36,
                      child: const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            colors: [Color(0xC7FFF3BD), Color(0x00FFF3BD)],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Align(
                  alignment: const Alignment(.93, -.33),
                  child: Opacity(
                    opacity: .85,
                    child: _Drift(
                      motion: motion,
                      phase: .22,
                      sway: 14,
                      lift: 2,
                      child: _VectorCloud(width: width * .29),
                    ),
                  ),
                ),
                Align(
                  alignment: const Alignment(-1.05, -.18),
                  child: Opacity(
                    opacity: .78,
                    child: _Drift(
                      motion: motion,
                      phase: .67,
                      sway: 12,
                      lift: 3,
                      child: _VectorCloud(width: width * .28),
                    ),
                  ),
                ),
                Align(
                  alignment: const Alignment(.83, -.72),
                  child: _Drift(
                    motion: motion,
                    phase: .35,
                    sway: 8,
                    lift: 9,
                    tilt: .065,
                    child: _VectorBalloon(size: width * .11),
                  ),
                ),
                Align(
                  alignment: const Alignment(-.94, .63),
                  child: _Windmill(motion: motion, width: width * .135),
                ),
                Positioned.fill(
                  child: RepaintBoundary(
                    child: CustomPaint(painter: _DriftingLeavesPainter(motion)),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class WordRainHomeTitle extends StatelessWidget {
  const WordRainHomeTitle({
    super.key,
    required this.width,
    required this.motion,
  });

  final double width;
  final Animation<double> motion;

  @override
  Widget build(BuildContext context) {
    final tile = width * .123;
    final markTop = tile * .86;
    return Semantics(
      container: true,
      image: true,
      label: 'WordSky Community Edition',
      excludeSemantics: true,
      child: SizedBox(
        width: width,
        height: width * .46 + markTop,
        child: RepaintBoundary(
          child: Stack(
            alignment: Alignment.topCenter,
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: markTop,
                child: _Drift(
                  motion: motion,
                  lift: 1.6,
                  breath: .012,
                  child: _VectorWordmark(width: width),
                ),
              ),
              for (final (index, label, angle) in const [
                (0, 'A', -.32),
                (1, 'W', .11),
                (2, 'D', .32),
              ])
                Positioned(
                  top: index == 1 ? 0 : tile * .30,
                  left: width * .29 + index * width * .145,
                  child: _Drift(
                    motion: motion,
                    phase: index * .24,
                    lift: tile * .10,
                    tilt: .049,
                    child: Transform.rotate(
                      angle: angle,
                      child: _LetterTile(label: label, size: tile),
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

class _VectorWordmark extends StatelessWidget {
  const _VectorWordmark({required this.width});
  final double width;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            'WordSky',
            textScaler: TextScaler.noScaling,
            style: TextStyle(
              color: Colors.white,
              fontSize: width * 0.20,
              fontWeight: FontWeight.w900,
              height: 0.98,
              letterSpacing: -0.8,
              shadows: const [
                Shadow(color: Color(0xFF0B3A75), offset: Offset(0, 4)),
                Shadow(
                  color: Color(0x88072347),
                  offset: Offset(0, 7),
                  blurRadius: 8,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: width * 0.08,
            vertical: width * 0.018,
          ),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFFEA6A), Color(0xFFFFBC16)],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFFFF6C9), width: 2),
            boxShadow: const [
              BoxShadow(color: Color(0xFFB56908), offset: Offset(0, 3)),
            ],
          ),
          child: Text(
            'Community Edition',
            textScaler: TextScaler.noScaling,
            style: TextStyle(
              color: const Color(0xFF102E53),
              fontSize: width * 0.068,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ],
    ),
  );
}

class _VectorCloud extends StatelessWidget {
  const _VectorCloud({required this.width});
  final double width;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(width, width * 0.48),
    painter: const _VectorCloudPainter(),
  );
}

class _VectorCloudPainter extends CustomPainter {
  const _VectorCloudPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()..color = const Color(0xE8FFFFFF);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.08, h * 0.46, w * 0.84, h * 0.44),
        Radius.circular(h * 0.28),
      ),
      paint,
    );
    canvas.drawCircle(Offset(w * 0.30, h * 0.52), h * 0.29, paint);
    canvas.drawCircle(Offset(w * 0.52, h * 0.38), h * 0.36, paint);
    canvas.drawCircle(Offset(w * 0.72, h * 0.52), h * 0.26, paint);
  }

  @override
  bool shouldRepaint(covariant _VectorCloudPainter oldDelegate) => false;
}

class _VectorBalloon extends StatelessWidget {
  const _VectorBalloon({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(size, size * 1.35),
    painter: const _VectorBalloonPainter(),
  );
}

class _VectorBalloonPainter extends CustomPainter {
  const _VectorBalloonPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;
    final rope = Paint()
      ..color = const Color(0xFF6B4226)
      ..strokeWidth = 1.4;
    canvas.drawLine(Offset(cx - w * 0.14, h * 0.62), Offset(cx - w * 0.08, h * 0.78), rope);
    canvas.drawLine(Offset(cx + w * 0.14, h * 0.62), Offset(cx + w * 0.08, h * 0.78), rope);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, h * 0.83), width: w * 0.28, height: h * 0.13),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFF9B6435),
    );
    final dome = Rect.fromCenter(center: Offset(cx, h * 0.35), width: w * 0.86, height: h * 0.60);
    canvas.drawOval(
      dome,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFF6D5A), Color(0xFFFFB53D), Color(0xFFFF6D5A)],
        ).createShader(dome),
    );
  }

  @override
  bool shouldRepaint(covariant _VectorBalloonPainter oldDelegate) => false;
}

class _VectorMeadowBackdropPainter extends CustomPainter {
  const _VectorMeadowBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final skyRect = Offset.zero & size;
    canvas.drawRect(
      skyRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF146AD1),
            Color(0xFF3FA0F2),
            Color(0xFF98DCFF),
            Color(0xFFDDF5FF),
          ],
          stops: [0.0, 0.36, 0.68, 0.82],
        ).createShader(skyRect),
    );
    // Distant hills
    final farHill = Path()
      ..moveTo(0, h * 0.75)
      ..quadraticBezierTo(w * 0.28, h * 0.64, w * 0.56, h * 0.73)
      ..quadraticBezierTo(w * 0.82, h * 0.65, w, h * 0.74)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(farHill, Paint()..color = const Color(0xFF6FB76B));
    // Mid green meadow
    final midHill = Path()
      ..moveTo(0, h * 0.80)
      ..quadraticBezierTo(w * 0.32, h * 0.73, w * 0.68, h * 0.81)
      ..quadraticBezierTo(w * 0.88, h * 0.76, w, h * 0.79)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      midHill,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF7FD14B), Color(0xFF3A8F27)],
        ).createShader(Rect.fromLTWH(0, h * 0.73, w, h * 0.27)),
    );
    // Foreground sunlit mound
    final fg = Path()
      ..moveTo(0, h * 0.88)
      ..quadraticBezierTo(w * 0.5, h * 0.82, w, h * 0.90)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(fg, Paint()..color = const Color(0xFF4CA830));
  }

  @override
  bool shouldRepaint(covariant _VectorMeadowBackdropPainter oldDelegate) => false;
}

class _LetterTile extends StatelessWidget {
  const _LetterTile({required this.label, required this.size});

  final String label;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFFEF5), Color(0xFFFFDB92)],
        ),
        borderRadius: BorderRadius.circular(size * .19),
        border: Border.all(color: const Color(0xFFFFFBDB), width: 1.1),
        boxShadow: const [
          BoxShadow(color: Color(0xFFDC8909), offset: Offset(0, 3)),
          BoxShadow(
            color: Color(0x6A162746),
            offset: Offset(0, 6),
            blurRadius: 8,
          ),
        ],
      ),
      child: FittedBox(
        child: Text(
          label,
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            color: const Color(0xFF623011),
            fontWeight: FontWeight.w900,
            fontSize: size * .67,
            height: 1,
          ),
        ),
      ),
    );
  }
}

class _Windmill extends StatelessWidget {
  const _Windmill({required this.motion, required this.width});

  final Animation<double> motion;
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width * 1.35,
      height: width * 1.68,
      child: Stack(
        alignment: Alignment.bottomCenter,
        clipBehavior: Clip.none,
        children: [
          CustomPaint(
            size: Size(width * .76, width * 1.1),
            painter: const _VectorMillPainter(),
          ),
          Positioned(
            top: 0,
            child: RotationTransition(
              turns: motion,
              child: CustomPaint(
                size: Size.square(width * 1.11),
                painter: const _VectorSailsPainter(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VectorMillPainter extends CustomPainter {
  const _VectorMillPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final body = Path()
      ..moveTo(w * 0.25, h * 0.14)
      ..lineTo(w * 0.75, h * 0.14)
      ..lineTo(w * 0.90, h)
      ..lineTo(w * 0.10, h)
      ..close();
    canvas.drawPath(body, Paint()..color = const Color(0xFFF3E2C1));
    final roof = Path()
      ..moveTo(w * 0.18, h * 0.16)
      ..lineTo(w * 0.50, 0)
      ..lineTo(w * 0.82, h * 0.16)
      ..close();
    canvas.drawPath(roof, Paint()..color = const Color(0xFFB55132));
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(w * 0.38, h * 0.72, w * 0.24, h * 0.28),
        topLeft: const Radius.circular(8),
        topRight: const Radius.circular(8),
      ),
      Paint()..color = const Color(0xFF7B4A2A),
    );
  }

  @override
  bool shouldRepaint(covariant _VectorMillPainter oldDelegate) => false;
}

class _VectorSailsPainter extends CustomPainter {
  const _VectorSailsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.48;
    for (var i = 0; i < 4; i++) {
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(i * math.pi / 2);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(-4, -r, 8, r),
          const Radius.circular(3),
        ),
        Paint()..color = const Color(0xFF7A4824),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(3, -r + 4, r * 0.26, r * 0.72),
          const Radius.circular(3),
        ),
        Paint()..color = const Color(0xFFFFF4DA),
      );
      canvas.restore();
    }
    canvas.drawCircle(c, 5.5, Paint()..color = const Color(0xFF5D3418));
  }

  @override
  bool shouldRepaint(covariant _VectorSailsPainter oldDelegate) => false;
}

class _Drift extends StatelessWidget {
  const _Drift({
    required this.motion,
    required this.child,
    this.phase = 0,
    this.sway = 0,
    this.lift = 0,
    this.tilt = 0,
    this.breath = 0,
  });

  final Animation<double> motion;
  final Widget child;
  final double phase;
  final double sway;
  final double lift;
  final double tilt;
  final double breath;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: motion,
      child: child,
      builder: (context, child) {
        final angle = (motion.value + phase) * 2 * math.pi;
        final wave = math.sin(angle);
        return Transform.translate(
          offset: Offset(sway * wave, lift * math.cos(angle)),
          child: Transform.rotate(
            angle: tilt * wave,
            alignment: Alignment.center,
            child: Transform.scale(
              scale: 1 + wave * breath,
              alignment: Alignment.center,
              child: child,
            ),
          ),
        );
      },
    );
  }
}

/// Occasional tiny sunlit leaves drifting gently across the homepage sky.
class _DriftingLeavesPainter extends CustomPainter {
  _DriftingLeavesPainter(this.motion) : super(repaint: motion);
  final Animation<double> motion;
  final Paint _paint = Paint()..style = PaintingStyle.fill;
  final Path _leafPath = Path();

  static const _leaves = [
    (0.18, 0.14, 0.0, 9.0, Color(0xCC76C143)),
    (0.76, 0.30, 0.27, 8.0, Color(0xCC8FCF54)),
    (0.32, 0.52, 0.55, 7.5, Color(0xCC5EA93B)),
    (0.84, 0.68, 0.78, 8.5, Color(0xCC99D15C)),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final t = motion.value;
    if (t == 0) return;
    for (final (baseX, baseY, offset, len, color) in _leaves) {
      final p = (t + offset) % 1.0;
      final x = (baseX + p * 0.28) % 1.0 * size.width;
      final y =
          (baseY + p * 0.24 + math.sin(p * math.pi * 4) * 0.025) %
          1.0 *
          size.height;
      final alpha = math.sin(p * math.pi).clamp(0.0, 1.0) * 0.85;
      if (alpha < 0.05) continue;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(math.sin(p * math.pi * 6) * 0.8 + 0.5);
      _leafPath
        ..reset()
        ..moveTo(-len, 0)
        ..quadraticBezierTo(0, -len * 0.65, len, 0)
        ..quadraticBezierTo(0, len * 0.65, -len, 0)
        ..close();
      canvas.drawPath(
        _leafPath,
        _paint..color = color.withValues(alpha: alpha),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _DriftingLeavesPainter oldDelegate) =>
      oldDelegate.motion != motion;
}
