import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'package:wordsky_community_edition/core/constants/wr_theme.dart';

import '../../domain/models/falling_word_object.dart';
import 'word_tile_typography.dart';

/// The neutral face is shared by correct and distractor words. Movement uses
/// paint transforms so a position update never changes the tile's layout.
class FallingWordCapsule extends StatefulWidget {
  final FallingWordObject word;
  final ValueChanged<FallingWordObject> onTap;
  final Color worldAccentColor;
  final Color worldPrimaryColor;

  const FallingWordCapsule({
    super.key,
    required this.word,
    required this.onTap,
    required this.worldAccentColor,
    required this.worldPrimaryColor,
  });

  @override
  State<FallingWordCapsule> createState() => _FallingWordCapsuleState();
}

class _FallingWordCapsuleState extends State<FallingWordCapsule> {
  Widget? _neutralFace;
  double? _faceWidth;

  @override
  void didUpdateWidget(FallingWordCapsule oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.word, widget.word)) {
      _neutralFace = null;
    }
  }

  Widget _makeNeutralFace() => RepaintBoundary(
    child: _face(
      background: const Color(0xFFFFF5DC),
      border: const Color(0xFFFFCF4A),
      lip: const Color(0xFFE8970E),
      ink: const Color(0xFF102E53),
    ),
  );

  Widget _face({
    required Color background,
    required Color border,
    required Color lip,
    required Color ink,
  }) {
    final word = widget.word;
    return SizedBox(
      width: word.width,
      height: word.height,
      child: CustomPaint(
        painter: ArcadeTilePainter(
          background: background,
          rim: border,
          base: lip,
        ),
        child: Center(
          child: Padding(
            padding: WordTileTypography.padding,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                word.text,
                textAlign: TextAlign.center,
                textDirection: TextDirection.ltr,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.visible,
                style: WordTileTypography.style.copyWith(color: ink),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _feedbackFace() {
    final word = widget.word;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final t = reducedMotion ? 0.0 : word.tapAnimProgress;
    final fade = (1 - t * (word.isWrongTap ? 1 : 1.15)).clamp(0.0, 1.0);
    final edge = (word.isWrongTap ? WRTheme.redLip : WRTheme.greenLip)
        .withValues(alpha: fade);
    final face = _face(
      background: (word.isWrongTap ? WRTheme.red : WRTheme.green).withValues(
        alpha: fade,
      ),
      border: edge,
      lip: edge,
      ink: Colors.white.withValues(alpha: fade),
    );
    if (reducedMotion) return face;
    if (word.isWrongTap) {
      return Transform.scale(
        scale: 1 - t * .32,
        child: Transform.rotate(angle: math.sin(t * 22) * .14, child: face),
      );
    }
    final scale = t <= .22
        ? 1 - t / .22 * .14
        : .86 + math.sin((t - .22) / .78 * math.pi * .8) * .27;
    return Transform.scale(scale: scale, child: face);
  }

  void _tap() => widget.onTap(widget.word);

  @override
  Widget build(BuildContext context) {
    final word = widget.word;
    if (word.isTapped && word.tapAnimProgress >= 1) {
      return const SizedBox.shrink();
    }
    if (_neutralFace == null || _faceWidth != word.width) {
      _faceWidth = word.width;
      _neutralFace = _makeNeutralFace();
    }
    return Positioned(
      left: 0,
      top: 0,
      width: word.width,
      height: word.height,
      child: Transform.translate(
        offset: word.visualRect.topLeft,
        child: IgnorePointer(
          ignoring: word.isTapped,
          child: Semantics(
            button: true,
            enabled: !word.isTapped,
            onTap: word.isTapped ? null : _tap,
            child: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: (event) {
                if ((event.buttons & kPrimaryButton) != 0) _tap();
              },
              child: Align(
                alignment: Alignment.topCenter,
                child: word.isTapped ? _feedbackFace() : _neutralFace,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ArcadeTilePainter extends CustomPainter {
  final Color background;
  final Color rim;
  final Color base;
  const ArcadeTilePainter({
    required this.background,
    required this.rim,
    required this.base,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTRB(1.5, 1.5, size.width - 1.5, size.height - 7);
    final face = RRect.fromRectAndRadius(rect, const Radius.circular(18));
    final paint = Paint();
    final shadowColor = const Color(0xFF143B53)
        .withValues(alpha: background.a * .34);
    if (background.a >= 1) {
      canvas.drawRRect(
        face.shift(const Offset(0, 7)),
        paint
          ..color = shadowColor
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );
      paint.maskFilter = null;
    } else {
      // Avoid per-frame GPU blur passes while tap-feedback tiles fade out.
      canvas.drawRRect(
        face.shift(const Offset(0, 7)),
        paint..color = shadowColor,
      );
    }
    canvas.drawRRect(face.shift(const Offset(0, 5)), paint..color = base);
    canvas.drawRRect(
      face,
      paint
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(
              background,
              Colors.white.withValues(alpha: background.a),
              .72,
            )!,
            background,
            Color.lerp(background, rim, .22)!,
          ],
          stops: const [0, .55, 1],
        ).createShader(rect),
    );
    paint.shader = null;
    canvas.drawRRect(
      face,
      paint
        ..color = rim
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    canvas.drawPath(
      Path()
        ..moveTo(11, 8)
        ..quadraticBezierTo(size.width * .28, 3.5, size.width * .59, 5),
      paint
        ..color = Colors.white.withValues(alpha: background.a * .88)
        ..strokeWidth = 1.9
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant ArcadeTilePainter oldDelegate) =>
      background != oldDelegate.background ||
      rim != oldDelegate.rim ||
      base != oldDelegate.base;
}
