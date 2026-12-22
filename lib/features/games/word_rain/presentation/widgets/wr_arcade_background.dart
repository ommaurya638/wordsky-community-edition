import 'dart:math' as math;

import 'package:flutter/material.dart';

enum WRSkyScene { menu, playfield, map }

/// Static scenery is painted separately from letters and game controls.
class WRArcadeBackground extends StatelessWidget {
  final Color? accentTint;
  final WRSkyScene scene;

  const WRArcadeBackground({
    super.key,
    this.accentTint,
    this.scene = WRSkyScene.playfield,
  });

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      isComplex: true,
      painter: _SkyPainter(scene, accentTint),
      child: const SizedBox.expand(),
    ),
  );
}

class _SkyPainter extends CustomPainter {
  final WRSkyScene scene;
  final Color? accent;
  const _SkyPainter(this.scene, this.accent);

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final paint = Paint();
    final top = switch (scene) {
      WRSkyScene.menu => const Color(0xFF1257A6),
      WRSkyScene.playfield => const Color(0xFF135189),
      WRSkyScene.map => const Color(0xFF17467D),
    };
    final horizon = switch (scene) {
      WRSkyScene.menu => const Color(0xFF57C4F2),
      WRSkyScene.playfield => const Color(0xFF329EC5),
      WRSkyScene.map => const Color(0xFF66BFE7),
    };
    canvas.drawRect(
      bounds,
      paint
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, Color.lerp(horizon, accent ?? horizon, .12)!],
        ).createShader(bounds),
    );
    paint.shader = null;
    if (scene == WRSkyScene.map) {
      _cloud(
        canvas,
        Offset(-24, size.height * .23),
        size.width * .42,
        const Color(0x38299CCD),
        paint,
      );
      _cloud(
        canvas,
        Offset(size.width * .74, size.height * .56),
        size.width * .41,
        const Color(0x508BCDE9),
        paint,
      );
      _bank(canvas, size, .82, const Color(0xFF96D7EC), paint);
      return;
    }
    if (scene == WRSkyScene.menu) {
      final sun = Offset(size.width * .79, size.height * .26);
      final radius = math.min(size.width * .21, size.height * .16);
      canvas.drawCircle(sun, radius, paint..color = const Color(0xFFFFD66A));
      canvas.drawArc(
        Rect.fromCircle(center: sun, radius: radius + 12),
        -2.48,
        1.85,
        false,
        paint
          ..color = const Color(0xFFFFEBA5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      paint.style = PaintingStyle.fill;
      _cloud(
        canvas,
        Offset(-18, size.height * .37),
        size.width * .47,
        const Color(0xFF96DBEF),
        paint,
      );
      _cloud(
        canvas,
        Offset(size.width * .72, size.height * .48),
        size.width * .37,
        const Color(0xFFBCE9F5),
        paint,
      );
    } else {
      _cloud(
        canvas,
        Offset(size.width * .85, size.height * .16),
        size.width * .30,
        const Color(0x284CC0ED),
        paint,
      );
      _cloud(
        canvas,
        Offset(-30, size.height * .58),
        size.width * .37,
        const Color(0x306ED9FF),
        paint,
      );
      _cloud(
        canvas,
        Offset(size.width * .81, size.height * .74),
        size.width * .33,
        const Color(0x40BCE9F5),
        paint,
      );
      _cloud(
        canvas,
        Offset(-16, size.height * .82),
        size.width * .45,
        const Color(0x307BCBEA),
        paint,
      );
    }
    _bank(
      canvas,
      size,
      scene == WRSkyScene.menu ? .74 : .92,
      scene == WRSkyScene.menu
          ? const Color(0xFFA0D9EF)
          : const Color(0x4063C8F1),
      paint,
    );
    _bank(
      canvas,
      size,
      scene == WRSkyScene.menu ? .84 : .97,
      scene == WRSkyScene.menu
          ? const Color(0xFFFFF8E7)
          : const Color(0x5089DAF5),
      paint,
    );
  }

  void _bank(
    Canvas canvas,
    Size size,
    double fraction,
    Color color,
    Paint paint,
  ) {
    final y = size.height * fraction;
    final w = size.width;
    canvas.drawPath(
      Path()
        ..moveTo(0, y + 14)
        ..cubicTo(w * .12, y - 20, w * .32, y + 23, w * .48, y + 3)
        ..cubicTo(w * .7, y - 24, w * .85, y + 12, w, y - 10)
        ..lineTo(w, size.height)
        ..lineTo(0, size.height)
        ..close(),
      paint..color = color,
    );
  }

  void _cloud(
    Canvas canvas,
    Offset origin,
    double width,
    Color color,
    Paint paint,
  ) {
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.scale(width / 100);
    canvas.drawPath(
      Path()
        ..moveTo(0, 20)
        ..quadraticBezierTo(4, 10, 22, 10)
        ..cubicTo(25, -3, 44, -9, 56, 4)
        ..quadraticBezierTo(76, 1, 82, 13)
        ..quadraticBezierTo(97, 13, 100, 20)
        ..quadraticBezierTo(63, 25, 0, 20)
        ..close(),
      paint..color = color,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SkyPainter oldDelegate) =>
      oldDelegate.scene != scene || oldDelegate.accent != accent;
}
