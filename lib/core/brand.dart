import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'theme.dart';

/// The brand mark: a route with a start dot and an arrowhead.
///
/// A road with perspective ("two edges converging") was tried first and read as
/// the letter A at icon size, so the mark is a single bold stroke instead — it
/// survives a 48 px launcher without relying on thin lane dashes.
class MileLogMark extends StatelessWidget {
  const MileLogMark({super.key, this.size = 30});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.29),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF16303A), Color(0xFF091219)],
        ),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.45)),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withValues(alpha: 0.20),
            blurRadius: size * 0.30,
            offset: Offset(0, size * 0.06),
          ),
        ],
      ),
      child: CustomPaint(painter: _RouteMarkPainter()),
    );
  }
}

class _RouteMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // One S-curve from lower-left to upper-right: reads as a drive, not a
    // letter. The stroke stops short of the tip so its round cap cannot poke
    // through the arrowhead and read as a notch.
    final path = Path()
      ..moveTo(w * 0.26, h * 0.80)
      ..cubicTo(w * 0.62, h * 0.74, w * 0.34, h * 0.36, w * 0.63, h * 0.33);

    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.135
        ..strokeCap = StrokeCap.round,
    );

    // Start dot.
    canvas.drawCircle(
      Offset(w * 0.26, h * 0.80),
      w * 0.085,
      Paint()..color = AppColors.accent,
    );

    // Arrowhead pointing along the end tangent (up and to the right).
    final tip = Offset(w * 0.72, h * 0.30);
    const tangent = Offset(0.86, -0.51);
    final dir = tangent / tangent.distance;
    final normal = Offset(-dir.dy, dir.dx);
    final base = tip - dir * (w * 0.26);
    canvas.drawPath(
      Path()
        ..moveTo(tip.dx, tip.dy)
        ..lineTo(base.dx + normal.dx * w * 0.155, base.dy + normal.dy * w * 0.155)
        ..lineTo(base.dx - normal.dx * w * 0.155, base.dy - normal.dy * w * 0.155)
        ..close(),
      Paint()..color = AppColors.accent,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Faint dashed route painted behind a panel. Gives flat cards a sense of
/// depth without shipping a bitmap.
class RouteWatermark extends StatelessWidget {
  const RouteWatermark({super.key, this.opacity = 0.16});

  final double opacity;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: CustomPaint(
          painter: _RoutePainter(opacity: opacity),
          size: Size.infinite,
        ),
      );
}

class _RoutePainter extends CustomPainter {
  _RoutePainter({required this.opacity});

  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.accent.withValues(alpha: opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    // Kept in the top-right corner, clear of the deduction number and the rate
    // badge: a route under the figures read as data or a notification dot.
    final path = Path()
      ..moveTo(size.width * 0.52, size.height * 0.16)
      ..cubicTo(
        size.width * 0.72, size.height * 0.06,
        size.width * 0.86, size.height * 0.30,
        size.width * 1.02, size.height * 0.20,
      );

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      const dash = 9.0;
      const gap = 8.0;
      while (distance < metric.length) {
        final end = (distance + dash).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance = end + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RoutePainter old) => old.opacity != opacity;
}

/// Bezier sampler used by tests/tools that need the mark as points.
List<Offset> markRoutePoints(Size size, {int steps = 24}) {
  final w = size.width;
  final h = size.height;
  final p0 = Offset(w * 0.26, h * 0.80);
  final c1 = Offset(w * 0.62, h * 0.74);
  final c2 = Offset(w * 0.34, h * 0.36);
  final p3 = Offset(w * 0.70, h * 0.30);
  return [
    for (var i = 0; i <= steps; i++)
      () {
        final t = i / steps;
        final mt = 1 - t;
        return Offset(
          mt * mt * mt * p0.dx + 3 * mt * mt * t * c1.dx + 3 * mt * t * t * c2.dx + t * t * t * p3.dx,
          mt * mt * mt * p0.dy + 3 * mt * mt * t * c1.dy + 3 * mt * t * t * c2.dy + t * t * t * p3.dy,
        );
      }(),
  ];
}

/// Bounding box of the mark's stroke, used by the golden test that checks it
/// stays inside the tile.
Rect markBounds(Size size) {
  final pts = markRoutePoints(size);
  var left = double.infinity, top = double.infinity;
  var right = -double.infinity, bottom = -double.infinity;
  for (final p in pts) {
    left = math.min(left, p.dx);
    top = math.min(top, p.dy);
    right = math.max(right, p.dx);
    bottom = math.max(bottom, p.dy);
  }
  return Rect.fromLTRB(left, top, right, bottom);
}
