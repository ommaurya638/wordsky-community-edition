import 'package:flutter/material.dart';

class FallingWordObject {
  final String id;
  final String text;
  final bool isCorrect;
  double x; // Current X position (pixels)
  double y; // Current Y position (pixels)
  final double speed; // Pixels per second
  double baseLaneX; // Center lane before sway, adjusted when the field resizes
  final double swayAmplitude;
  final double swaySpeed;
  double swayTime;
  double width;
  final double height;
  final Color pillColor;
  final Color borderColor;
  final Color textColor;
  bool isTapped;
  double tapAnimProgress; // 0.0 -> 1.0 during burst/fade
  bool isWrongTap;

  FallingWordObject({
    required this.id,
    required this.text,
    required this.isCorrect,
    required this.x,
    required this.y,
    required this.speed,
    required this.baseLaneX,
    this.swayAmplitude = 8.0,
    this.swaySpeed = 2.0,
    this.swayTime = 0.0,
    this.width = 110.0,
    this.height = 44.0,
    this.pillColor = const Color(0xFF1E293B),
    this.borderColor = const Color(0xFF64748B),
    this.textColor = Colors.white,
    this.isTapped = false,
    this.tapAnimProgress = 0.0,
    this.isWrongTap = false,
  });

  Rect get hitBounds => visualRect;

  Rect get visualRect =>
      Rect.fromCenter(center: Offset(x, y), width: width, height: height);
}
