import 'package:flutter/material.dart';

import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../data/models/watch_coverage.dart';

class CoverageBar extends StatelessWidget {
  const CoverageBar({
    super.key,
    required this.coverage,
    required this.duration,
    required this.revision,
    this.height = 8,
    this.color,
    this.trackColor,
  });

  final WatchCoverage coverage;
  final int duration;
  final int revision;
  final double height;
  final Color? color;
  final Color? trackColor;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox(
        height: height.h,
        width: double.infinity,
        child: CustomPaint(
          painter: CoveragePainter(
            coverage: coverage,
            duration: duration,
            revision: revision,
            color: color ?? palette.accent,
            track: trackColor ?? palette.accent.withValues(alpha: .14),
          ),
        ),
      ),
    );
  }
}

class CoveragePainter extends CustomPainter {
  CoveragePainter({
    required this.coverage,
    required this.duration,
    required this.revision,
    required this.color,
    required this.track,
    this.position,
    this.thumbScale = 1,
  });

  final WatchCoverage coverage;
  final int duration;
  final int revision;
  final Color color;
  final Color track;
  final double? position;
  final double thumbScale;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = Radius.circular(size.height / 2);
    final full = RRect.fromRectAndRadius(Offset.zero & size, radius);
    canvas.drawRRect(full, Paint()..color = track);
    if (duration <= 0) return;
    canvas.save();
    canvas.clipRRect(full);
    final paint = Paint()..color = color;
    for (final (start, end) in coverage.ranges(duration)) {
      final left = size.width * start / duration;
      final right = size.width * end / duration;
      final width = right - left < 2 ? 2.0 : right - left;
      canvas.drawRect(Rect.fromLTWH(left, 0, width, size.height), paint);
    }
    canvas.restore();
    final marker = position;
    if (marker != null) {
      final x = size.width * (marker / duration).clamp(0.0, 1.0);
      canvas.drawCircle(
        Offset(x, size.height / 2),
        size.height * 1.5 * thumbScale,
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        Offset(x, size.height / 2),
        size.height * .9 * thumbScale,
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(CoveragePainter old) =>
      old.revision != revision ||
      old.duration != duration ||
      old.position != position ||
      old.thumbScale != thumbScale ||
      old.color != color ||
      old.track != track;
}
