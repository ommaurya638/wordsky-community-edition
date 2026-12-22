import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/models/game_particle.dart';
import '../controllers/word_rain_controller.dart';

class ParticleEffectsPainter extends CustomPainter {
  final WordRainController controller;
  final double Function() phase;
  final Paint _paint = Paint();
  final Path _spark = Path();

  ParticleEffectsPainter({required this.controller, required this.phase})
    : super(repaint: controller);

  @override
  void paint(Canvas canvas, Size size) {
    final state = controller.state;
    if (state.screenShake > 0) {
      final outline = RRect.fromRectAndRadius(
        (Offset.zero & size).deflate(2),
        const Radius.circular(15),
      );
      canvas.drawRRect(
        outline,
        _paint
          ..color = const Color(0xFFFF544C)
              .withValues(alpha: state.screenShake * .38)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4 + 4 * state.screenShake,
      );
    }
    if (state.activeParticles.isEmpty) return;
    final shake = state.screenShake * 4;
    if (shake != 0) {
      final angle = phase() * 40;
      canvas.save();
      canvas.translate(math.sin(angle) * shake, math.cos(angle) * shake);
    }

    for (final p in state.activeParticles) {
      if (p.isDead) continue;
      final position = Offset(p.x, p.y);
      switch (p.type) {
        case ParticleType.sparkle:
          _paint
            ..color = p.color.withValues(alpha: p.life)
            ..style = PaintingStyle.fill;
          final radius = p.size * p.life;
          _spark
            ..reset()
            ..moveTo(p.x, p.y - radius)
            ..lineTo(p.x + radius * .62, p.y)
            ..lineTo(p.x, p.y + radius)
            ..lineTo(p.x - radius * .62, p.y)
            ..close();
          canvas.drawPath(_spark, _paint);
        case ParticleType.burstCircle || ParticleType.shockwaveRing:
          final wave = p.type == ParticleType.shockwaveRing;
          final radius = p.size * (1 + (1 - p.life) * (wave ? 3.5 : 2));
          if (!wave && p.size >= 28) {
            // Layered soft golden halo flash behind correct catches (no blur cost)
            _paint
              ..color = const Color(0xFFFFE57F).withValues(alpha: p.life * .15)
              ..style = PaintingStyle.fill;
            canvas.drawCircle(position, radius * 1.32, _paint);
            _paint.color = const Color(0xFFFFF3B4)
                .withValues(alpha: p.life * .22);
            canvas.drawCircle(position, radius * 0.92, _paint);
          }
          _paint
            ..color = p.color.withValues(alpha: p.life * (wave ? .9 : .78))
            ..style = PaintingStyle.stroke
            ..strokeWidth = (wave ? 3.5 : 2.6) * p.life;
          canvas.drawCircle(position, radius, _paint);
        case ParticleType.floatingText:
          final textPainter = p.getCachedPainter();
          if (textPainter == null) continue;
          canvas.save();
          final scale = 1 + (1 - p.life) * .3;
          canvas.translate(position.dx, position.dy);
          canvas.scale(scale, scale);
          textPainter.paint(
            canvas,
            Offset(-textPainter.width * .5, -textPainter.height * .5),
          );
          canvas.restore();
      }
    }
    if (shake != 0) canvas.restore();
  }

  @override
  bool shouldRepaint(covariant ParticleEffectsPainter oldDelegate) =>
      oldDelegate.controller != controller;
}
