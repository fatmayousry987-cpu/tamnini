// ignore_for_file: deprecated_member_use

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/theme/app_palette.dart';

/// A circle with an arc that follows [progress].
///
/// The arc is decoration only. State never comes from it.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.progress,
    required this.child,
    this.size = 196,
    this.stroke = 6,
  });

  /// From 0 to 1.
  final double progress;

  /// The content in the middle of the circle.
  final Widget child;

  /// The width of the circle in design points.
  final double size;

  /// The width of the arc in design points.
  final double stroke;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return SizedBox(
      width: size.w,
      height: size.w,
      child: CustomPaint(
        painter: ProgressRingPainter(
          progress: progress,
          stroke: stroke.r,
          trackColor: colors.surfaceTint,
          arcColor: colors.primary,
        ),
        child: Center(child: child),
      ),
    );
  }
}

/// Track and arc of the [ProgressRing].
class ProgressRingPainter extends CustomPainter {
  const ProgressRingPainter({
    required this.progress,
    required this.stroke,
    required this.trackColor,
    required this.arcColor,
  });

  final double progress;
  final double stroke;

  /// The full circle behind the arc.
  final Color trackColor;

  /// The arc that follows the progress.
  final Color arcColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.max(0.0, size.shortestSide / 2 - stroke / 2);

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = trackColor;
    canvas.drawCircle(center, radius, track);

    if (progress <= 0) return;

    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = arcColor;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(ProgressRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.stroke != stroke ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.arcColor != arcColor;
  }
}
