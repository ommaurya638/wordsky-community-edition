import 'package:flutter/material.dart';

enum ParticleType { sparkle, burstCircle, floatingText, shockwaveRing }

class GameParticle {
  double x;
  double y;
  double vx;
  double vy;
  double life; // 1.0 -> 0.0
  final double decayRate; // per second
  final Color color;
  final double size;
  final ParticleType type;
  final String? text;
  final double? targetScale;

  GameParticle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.color,
    required this.size,
    this.life = 1.0,
    this.decayRate = 2.0,
    this.type = ParticleType.sparkle,
    this.text,
    this.targetScale = 1.0,
  });

  bool get isDead => life <= 0.0;

  TextPainter? _cachedPainter;

  /// Returns a pre-computed and pre-laid-out TextPainter for floating text particles.
  /// Computed once on first access to eliminate expensive font shaping and text layout in paint() every frame.
  TextPainter? getCachedPainter() {
    if (text == null) return null;
    if (_cachedPainter != null) return _cachedPainter;
    final textSpan = TextSpan(
      text: text,
      style: TextStyle(
        color: color,
        fontFamily: 'Nunito',
        fontSize: size,
        fontWeight: FontWeight.w900,
        letterSpacing: 0.5,
        shadows: const [
          Shadow(color: Colors.black87, offset: Offset(0, 2), blurRadius: 4),
        ],
      ),
    );
    _cachedPainter = TextPainter(
      text: textSpan,
      textDirection: TextDirection.ltr,
    )..layout();
    return _cachedPainter;
  }

  void update(double dt) {
    x += vx * dt;
    y += vy * dt;
    vy += 120.0 * dt; // slight gravity
    life -= decayRate * dt;
    if (life < 0) life = 0;
  }

  void dispose() {
    _cachedPainter?.dispose();
    _cachedPainter = null;
  }
}
