import 'package:flutter/material.dart';

class WordTileTypography {
  static const padding = EdgeInsets.fromLTRB(10, 2, 10, 7);
  static const edgeInset = 4.0;
  static const height = 46.0;
  static const style = TextStyle(
    inherit: false,
    fontFamily: 'Nunito',
    fontSize: 16.5,
    height: 1.04,
    fontWeight: FontWeight.w900,
    letterSpacing: .1,
  );

  static double measureWidth(
    String label, {
    required TextScaler scaler,
    required bool boldText,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: boldText ? style.copyWith(fontWeight: FontWeight.bold) : style,
      ),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    final width = (painter.width + padding.horizontal).ceilToDouble();
    painter.dispose();
    return width;
  }
}
