import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class DrawnCheck extends StatefulWidget {
  const DrawnCheck({
    super.key,
    required this.size,
    required this.color,
    this.duration = const Duration(milliseconds: 1200),
  });

  final double size;
  final Color color;
  final Duration duration;

  @override
  State<DrawnCheck> createState() => _DrawnCheckState();
}

class _DrawnCheckState extends State<DrawnCheck>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  late final Animation<double> _circle = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.0, 0.55, curve: Curves.easeOutCubic),
  );

  late final Animation<double> _check = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.5, 1.0, curve: Curves.easeOutCubic),
  );

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) HapticFeedback.mediumImpact();
    });
    Future<void>.delayed(const Duration(milliseconds: 250), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        final pop = t > 0.8
            ? 1 + 0.07 * math.sin((t - 0.8) / 0.2 * math.pi)
            : 1.0;

        return Transform.scale(
          scale: pop,
          child: CustomPaint(
            size: Size.square(widget.size),
            painter: _CheckPainter(
              circle: _circle.value,
              check: _check.value,
              color: widget.color,
            ),
          ),
        );
      },
    );
  }
}

class _CheckPainter extends CustomPainter {
  const _CheckPainter({
    required this.circle,
    required this.check,
    required this.color,
  });

  final double circle;
  final double check;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.06;
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );

    canvas.drawCircle(
      rect.center,
      rect.width / 2,
      Paint()..color = color.withValues(alpha: 0.12 * circle),
    );

    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * circle,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = color
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round,
    );

    if (check <= 0) return;

    final path = Path()
      ..moveTo(size.width * 0.30, size.height * 0.52)
      ..lineTo(size.width * 0.44, size.height * 0.66)
      ..lineTo(size.width * 0.71, size.height * 0.37);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..color = color
      ..strokeWidth = stroke * 1.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (final metric in path.computeMetrics()) {
      canvas.drawPath(metric.extractPath(0, metric.length * check), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _CheckPainter oldDelegate) {
    return oldDelegate.circle != circle ||
        oldDelegate.check != check ||
        oldDelegate.color != color;
  }
}
