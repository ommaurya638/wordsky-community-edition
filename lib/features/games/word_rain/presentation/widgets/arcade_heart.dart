import 'dart:math' as math;

import 'package:flutter/material.dart';

class ArcadeHeart extends StatelessWidget {
  final bool filled;
  final double size;
  const ArcadeHeart({super.key, this.filled = true, required this.size});

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _HeartPainter(filled));
}

class _HeartPainter extends CustomPainter {
  static final Path _shape = Path()
    ..moveTo(24, 12)
    ..cubicTo(16, 1, 3, 6, 3, 17)
    ..cubicTo(3, 28, 13, 34, 24, 44)
    ..cubicTo(35, 34, 45, 28, 45, 17)
    ..cubicTo(45, 6, 32, 1, 24, 12)
    ..close();
  static final _glaze = const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF9C87), Color(0xFFFB4E68), Color(0xFFBD2049)],
    stops: [0, .45, 1],
  ).createShader(const Rect.fromLTWH(3, 5, 42, 39));
  static final _shine = Path()
    ..moveTo(8, 17)
    ..quadraticBezierTo(9, 10, 17, 11);
  final bool filled;
  const _HeartPainter(this.filled);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 48, size.height / 48);
    final paint = Paint();
    if (filled) {
      canvas.translate(0, 3);
      canvas.drawPath(_shape, paint..color = const Color(0xFF8F173B));
      canvas.translate(0, -3);
      canvas.drawPath(_shape, paint..shader = _glaze);
      paint.shader = null;
      canvas.drawPath(
        _shine,
        paint
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 2.6
          ..color = const Color(0xFFFFE2D8),
      );
    } else {
      canvas.drawPath(_shape, paint..color = const Color(0xFF273E5C));
      canvas.drawPath(
        _shape,
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..color = const Color(0xFF97ABC1),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _HeartPainter oldDelegate) =>
      filled != oldDelegate.filled;
}

class LivesHeart extends StatefulWidget {
  final bool filled;
  final bool lowLifePulse;
  const LivesHeart({
    super.key,
    required this.filled,
    this.lowLifePulse = false,
  });

  @override
  State<LivesHeart> createState() => _LivesHeartState();
}

class _LivesHeartState extends State<LivesHeart> with TickerProviderStateMixin {
  late final _motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 240),
    value: 1,
  );
  AnimationController? _pulse;

  void _syncPulse() {
    if (widget.lowLifePulse && widget.filled) {
      _pulse ??= AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 780),
      );
      if (!_pulse!.isAnimating) _pulse!.repeat(reverse: true);
    } else {
      _pulse?.stop();
      _pulse?.value = 0;
    }
  }

  @override
  void initState() {
    super.initState();
    _syncPulse();
  }

  @override
  void didUpdateWidget(LivesHeart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.filled != widget.filled) {
      if (MediaQuery.disableAnimationsOf(context)) {
        _motion.value = 1;
      } else {
        _motion.forward(from: 0);
      }
    }
    if (oldWidget.lowLifePulse != widget.lowLifePulse ||
        oldWidget.filled != widget.filled) {
      _syncPulse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final heart = AnimatedBuilder(
      animation: _motion,
      child: ArcadeHeart(filled: widget.filled, size: 22),
      builder: (_, child) {
        final decay = 1 - _motion.value;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Transform.rotate(
              angle: widget.filled
                  ? 0
                  : math.sin(_motion.value * 19) * .3 * decay,
              child: Transform.scale(
                scale: widget.filled
                    ? 1 + math.sin(_motion.value * math.pi) * .24
                    : 1 - .2 * decay,
                child: child,
              ),
            ),
            if (!widget.filled && decay > 0)
              Positioned.fill(
                child: Opacity(
                  opacity: decay,
                  child: Transform.scale(
                    scale: 1 + .18 * decay,
                    child: const ArcadeHeart(size: 22),
                  ),
                ),
              ),
            if (widget.filled && decay > 0)
              Positioned(
                right: -4,
                top: -3,
                child: Icon(
                  Icons.auto_awesome,
                  size: 10,
                  color: const Color(0xFFFFD275).withValues(alpha: decay),
                ),
              ),
          ],
        );
      },
    );
    final pulse = _pulse;
    if (pulse == null || !widget.lowLifePulse) return heart;
    return ScaleTransition(
      scale: Tween<double>(
        begin: 1.0,
        end: 1.14,
      ).animate(CurvedAnimation(parent: pulse, curve: Curves.easeInOut)),
      child: heart,
    );
  }

  @override
  void dispose() {
    _pulse?.dispose();
    _motion.dispose();
    super.dispose();
  }
}
