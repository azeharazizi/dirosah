import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../constants/dirosah_colors.dart';

/// Draws a delicate 8-point Islamic geometric star (Rub el Hizb) & floral rosette
/// as a subtle background watermark on hero cards (Sajda-inspired craftsmanship).
class RubElHizbWatermarkPainter extends CustomPainter {
  final Color color;
  final Alignment centerAlignment;
  final double radius;

  const RubElHizbWatermarkPainter({
    this.color = const Color(0x22D6B66C),
    this.centerAlignment = const Alignment(0.85, -0.65),
    this.radius = 95,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * (centerAlignment.x * 0.5 + 0.5);
    final cy = size.height * (centerAlignment.y * 0.5 + 0.5);
    final center = Offset(cx, cy);

    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final finePaint = Paint()
      ..color = color.withValues(alpha: (color.a * 0.55).clamp(0.0, 1.0))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    // Outer & inner geometric rings
    canvas.drawCircle(center, radius, finePaint);
    canvas.drawCircle(center, radius * 0.78, strokePaint);
    canvas.drawCircle(center, radius * 0.36, finePaint);

    // Draw 16-pointed geometric star (two overlapping 8-point stars)
    for (int layer = 0; layer < 4; layer++) {
      final rot = layer * (math.pi / 8);
      final path = Path();
      final r = radius * 0.78;
      for (int i = 0; i < 4; i++) {
        final angle = rot + i * (math.pi / 2);
        final pt = Offset(
          center.dx + r * math.cos(angle),
          center.dy + r * math.sin(angle),
        );
        if (i == 0) {
          path.moveTo(pt.dx, pt.dy);
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
      }
      path.close();
      canvas.drawPath(path, layer.isEven ? strokePaint : finePaint);
    }

    // Subtle radial rays
    for (int i = 0; i < 16; i++) {
      final angle = i * (math.pi / 8);
      final p1 = Offset(
        center.dx + radius * 0.36 * math.cos(angle),
        center.dy + radius * 0.36 * math.sin(angle),
      );
      final p2 = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      canvas.drawLine(p1, p2, finePaint);
    }
  }

  @override
  bool shouldRepaint(covariant RubElHizbWatermarkPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}

/// Draws a Sajda-style solar horizon arc from Subuh to Maghrib with current sun position.
class SunPathArcPainter extends CustomPainter {
  final double progress; // 0.0 (Subuh) to 1.0 (Maghrib)
  final bool isNight;

  const SunPathArcPainter({
    required this.progress,
    this.isNight = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final left = 18.0;
    final right = size.width - 18.0;
    final baselineY = size.height - 14.0;
    final arcWidth = right - left;
    final arcHeight = size.height - 26.0;

    // 1. Horizon dashed line
    final horizonPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.16)
      ..strokeWidth = 1.0;

    for (double x = left; x < right; x += 7) {
      canvas.drawLine(
        Offset(x, baselineY),
        Offset((x + 3.5).clamp(left, right), baselineY),
        horizonPaint,
      );
    }

    // 2. Background full parabola arc
    final bgArcPath = Path();
    const steps = 60;
    for (int i = 0; i <= steps; i++) {
      final t = i / steps;
      final x = left + arcWidth * t;
      final y = baselineY - math.sin(t * math.pi) * arcHeight;
      if (i == 0) {
        bgArcPath.moveTo(x, y);
      } else {
        bgArcPath.lineTo(x, y);
      }
    }

    final bgArcPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(bgArcPath, bgArcPaint);

    // 3. Active traversed arc
    final clamped = progress.clamp(0.0, 1.0);
    final activeArcPath = Path();
    final activeSteps = (steps * clamped).round();
    for (int i = 0; i <= activeSteps; i++) {
      final t = (i / steps).clamp(0.0, clamped);
      final x = left + arcWidth * t;
      final y = baselineY - math.sin(t * math.pi) * arcHeight;
      if (i == 0) {
        activeArcPath.moveTo(x, y);
      } else {
        activeArcPath.lineTo(x, y);
      }
    }

    final activeArcPaint = Paint()
      ..color = DirosahColors.goldAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(activeArcPath, activeArcPaint);

    // 4. Sun / Moon orb at current position
    final orbX = left + arcWidth * clamped;
    final orbY = baselineY - math.sin(clamped * math.pi) * arcHeight;
    final orbCenter = Offset(orbX, orbY);

    // Glow
    canvas.drawCircle(
      orbCenter,
      11,
      Paint()..color = DirosahColors.goldAccent.withValues(alpha: 0.28),
    );
    // Core
    canvas.drawCircle(
      orbCenter,
      5.5,
      Paint()..color = isNight ? const Color(0xFFF4ECDB) : DirosahColors.goldAccent,
    );
    canvas.drawCircle(
      orbCenter,
      2.5,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant SunPathArcPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.isNight != isNight;
}
