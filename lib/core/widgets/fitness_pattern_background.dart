import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// A full-screen background widget that renders a repeating grid of
/// semi-transparent fitness icons using [CustomPainter].
///
/// Icons are drawn to match the design mockups: upright (no rotation),
/// ~10 % opacity, olive-green color, evenly spaced in an offset grid.
class FitnessPatternBackground extends StatelessWidget {
  const FitnessPatternBackground({
    super.key,
    required this.child,
    this.iconColor,
    this.opacity,
  });

  final Widget child;
  final Color? iconColor;
  final double? opacity;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(
          child: ColoredBox(color: AppColors.background),
        ),
        Positioned.fill(
          child: Opacity(
            opacity: opacity ?? 0.10,
            child: CustomPaint(
              painter: _FitnessPatternPainter(
                color: iconColor ?? AppColors.patternIcon,
              ),
              size: Size.infinite,
            ),
          ),
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}

class _FitnessPatternPainter extends CustomPainter {
  _FitnessPatternPainter({required this.color});

  final Color color;

  static const double _cellSize = 90.0;
  static const double _iconSize = 30.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final cols = (size.width / _cellSize).ceil() + 1;
    final rows = (size.height / _cellSize).ceil() + 1;

    final drawFunctions = [
      _drawDumbbell,
      _drawRunningFigure,
      _drawSneaker,
      _drawWaterBottle,
      _drawBicepFlex,
      _drawWeightlifter,
      _drawJumpRope,
      _drawStopwatch,
      _drawYogaPose,
      _drawTrophy,
      _drawKettlebell,
      _drawBoxingGlove,
    ];

    for (int row = 0; row < rows; row++) {
      for (int col = 0; col < cols; col++) {
        final cx = col * _cellSize + _cellSize / 2;
        final cy = row * _cellSize + _cellSize / 2;

        // Offset odd rows for a staggered grid
        final offsetX = (row.isOdd) ? _cellSize * 0.5 : 0.0;

        final index = (row * cols + col) % drawFunctions.length;

        canvas.save();
        canvas.translate(cx + offsetX, cy);
        // No rotation — icons are upright like in the designs
        drawFunctions[index](canvas, _iconSize, paint, fillPaint);
        canvas.restore();
      }
    }
  }

  // ══════════════════════════════════════════════════════════════════════════
  // 1. Dumbbell — horizontal bar with rectangular weights
  // ══════════════════════════════════════════════════════════════════════════
  void _drawDumbbell(Canvas canvas, double s, Paint stroke, Paint fill) {
    final half = s / 2;
    canvas.drawLine(Offset(-half * 0.6, 0), Offset(half * 0.6, 0), stroke);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(-half, 0), width: s * 0.2, height: s * 0.5),
        const Radius.circular(2),
      ),
      stroke,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(half, 0), width: s * 0.2, height: s * 0.5),
        const Radius.circular(2),
      ),
      stroke,
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // 2. Running figure — stick figure mid-stride
  // ══════════════════════════════════════════════════════════════════════════
  void _drawRunningFigure(Canvas canvas, double s, Paint stroke, Paint fill) {
    final h = s * 0.5;
    canvas.drawCircle(Offset(0, -h), s * 0.11, stroke);
    canvas.drawLine(Offset(0, -h + s * 0.11), Offset(0, h * 0.25), stroke);
    canvas.drawLine(Offset(0, -h * 0.25), Offset(-s * 0.3, -h * 0.05), stroke);
    canvas.drawLine(Offset(0, -h * 0.25), Offset(s * 0.25, -h * 0.5), stroke);
    canvas.drawLine(Offset(0, h * 0.25), Offset(-s * 0.25, h), stroke);
    canvas.drawLine(Offset(0, h * 0.25), Offset(s * 0.3, h * 0.6), stroke);
  }

  // ══════════════════════════════════════════════════════════════════════════
  // 3. Sneaker / athletic shoe
  // ══════════════════════════════════════════════════════════════════════════
  void _drawSneaker(Canvas canvas, double s, Paint stroke, Paint fill) {
    final path = Path();
    final half = s / 2;
    // Heel
    path.moveTo(-half * 0.6, half * 0.1);
    path.lineTo(-half * 0.6, -half * 0.3);
    // Ankle curve
    path.quadraticBezierTo(-half * 0.3, -half * 0.5, 0, -half * 0.3);
    // Toe top
    path.lineTo(half * 0.5, -half * 0.3);
    path.quadraticBezierTo(half * 0.8, -half * 0.2, half * 0.8, half * 0.1);
    // Sole
    path.lineTo(-half * 0.6, half * 0.1);
    path.close();
    canvas.drawPath(path, stroke);
    // Sole line
    canvas.drawLine(
      Offset(-half * 0.6, half * 0.1),
      Offset(half * 0.8, half * 0.1),
      stroke,
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // 4. Water bottle / shaker
  // ══════════════════════════════════════════════════════════════════════════
  void _drawWaterBottle(Canvas canvas, double s, Paint stroke, Paint fill) {
    final half = s / 2;
    // Cap
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(0, -half * 0.7), width: s * 0.25, height: s * 0.15),
        const Radius.circular(2),
      ),
      stroke,
    );
    // Neck
    canvas.drawLine(Offset(-s * 0.08, -half * 0.6), Offset(-s * 0.08, -half * 0.4), stroke);
    canvas.drawLine(Offset(s * 0.08, -half * 0.6), Offset(s * 0.08, -half * 0.4), stroke);
    // Body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(0, half * 0.1), width: s * 0.35, height: s * 0.7),
        const Radius.circular(4),
      ),
      stroke,
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // 5. Bicep flex arm
  // ══════════════════════════════════════════════════════════════════════════
  void _drawBicepFlex(Canvas canvas, double s, Paint stroke, Paint fill) {
    final path = Path();
    final half = s / 2;
    // Forearm pointing up-right
    path.moveTo(-half * 0.5, half * 0.4);
    path.lineTo(-half * 0.1, 0);
    // Bicep bump
    path.quadraticBezierTo(half * 0.1, -half * 0.7, half * 0.4, -half * 0.3);
    // Upper arm going right-down
    path.lineTo(half * 0.6, half * 0.1);
    canvas.drawPath(path, stroke);
    // Fist
    canvas.drawCircle(Offset(-half * 0.5, half * 0.4), s * 0.08, fill);
  }

  // ══════════════════════════════════════════════════════════════════════════
  // 6. Weightlifter — person with barbell overhead
  // ══════════════════════════════════════════════════════════════════════════
  void _drawWeightlifter(Canvas canvas, double s, Paint stroke, Paint fill) {
    final h = s * 0.5;
    // Head
    canvas.drawCircle(Offset(0, -h * 0.4), s * 0.09, stroke);
    // Body
    canvas.drawLine(Offset(0, -h * 0.3), Offset(0, h * 0.25), stroke);
    // Legs spread
    canvas.drawLine(Offset(0, h * 0.25), Offset(-s * 0.2, h), stroke);
    canvas.drawLine(Offset(0, h * 0.25), Offset(s * 0.2, h), stroke);
    // Arms up holding bar
    canvas.drawLine(Offset(0, -h * 0.2), Offset(-s * 0.35, -h * 0.75), stroke);
    canvas.drawLine(Offset(0, -h * 0.2), Offset(s * 0.35, -h * 0.75), stroke);
    // Barbell
    canvas.drawLine(Offset(-s * 0.45, -h * 0.75), Offset(s * 0.45, -h * 0.75), stroke);
    // Weights
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(-s * 0.45, -h * 0.75), width: s * 0.08, height: s * 0.22),
        const Radius.circular(1),
      ),
      stroke,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(s * 0.45, -h * 0.75), width: s * 0.08, height: s * 0.22),
        const Radius.circular(1),
      ),
      stroke,
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // 7. Jump rope figure
  // ══════════════════════════════════════════════════════════════════════════
  void _drawJumpRope(Canvas canvas, double s, Paint stroke, Paint fill) {
    final h = s * 0.5;
    // Head
    canvas.drawCircle(Offset(0, -h * 0.5), s * 0.09, stroke);
    // Body
    canvas.drawLine(Offset(0, -h * 0.4), Offset(0, h * 0.15), stroke);
    // Arms out holding rope
    canvas.drawLine(Offset(0, -h * 0.2), Offset(-s * 0.25, 0), stroke);
    canvas.drawLine(Offset(0, -h * 0.2), Offset(s * 0.25, 0), stroke);
    // Legs together slightly bent
    canvas.drawLine(Offset(0, h * 0.15), Offset(-s * 0.08, h * 0.6), stroke);
    canvas.drawLine(Offset(0, h * 0.15), Offset(s * 0.08, h * 0.6), stroke);
    // Rope arc over head
    final ropePath = Path();
    ropePath.moveTo(-s * 0.25, 0);
    ropePath.quadraticBezierTo(0, -h * 1.1, s * 0.25, 0);
    canvas.drawPath(ropePath, stroke);
  }

  // ══════════════════════════════════════════════════════════════════════════
  // 8. Stopwatch / timer
  // ══════════════════════════════════════════════════════════════════════════
  void _drawStopwatch(Canvas canvas, double s, Paint stroke, Paint fill) {
    final r = s * 0.32;
    // Main circle
    canvas.drawCircle(Offset(0, s * 0.05), r, stroke);
    // Top button
    canvas.drawLine(Offset(0, s * 0.05 - r), Offset(0, s * 0.05 - r - s * 0.12), stroke);
    // Small top bar
    canvas.drawLine(
      Offset(-s * 0.06, s * 0.05 - r - s * 0.12),
      Offset(s * 0.06, s * 0.05 - r - s * 0.12),
      stroke,
    );
    // Clock hands
    canvas.drawLine(Offset(0, s * 0.05), Offset(0, s * 0.05 - r * 0.6), stroke);
    canvas.drawLine(Offset(0, s * 0.05), Offset(r * 0.45, s * 0.05), stroke);
  }

  // ══════════════════════════════════════════════════════════════════════════
  // 9. Yoga / stretching pose — seated forward fold
  // ══════════════════════════════════════════════════════════════════════════
  void _drawYogaPose(Canvas canvas, double s, Paint stroke, Paint fill) {
    final h = s * 0.5;
    // Head
    canvas.drawCircle(Offset(s * 0.15, -h * 0.3), s * 0.09, stroke);
    // Torso leaning forward
    canvas.drawLine(Offset(0, 0), Offset(s * 0.15, -h * 0.2), stroke);
    // Legs extended
    canvas.drawLine(Offset(0, 0), Offset(-s * 0.4, h * 0.15), stroke);
    canvas.drawLine(Offset(0, 0), Offset(s * 0.35, h * 0.15), stroke);
    // Arms reaching forward
    canvas.drawLine(Offset(s * 0.1, -h * 0.1), Offset(s * 0.4, -h * 0.05), stroke);
  }

  // ══════════════════════════════════════════════════════════════════════════
  // 10. Trophy / cup
  // ══════════════════════════════════════════════════════════════════════════
  void _drawTrophy(Canvas canvas, double s, Paint stroke, Paint fill) {
    final half = s / 2;
    // Cup body
    final cupPath = Path();
    cupPath.moveTo(-half * 0.4, -half * 0.5);
    cupPath.lineTo(-half * 0.25, half * 0.1);
    cupPath.quadraticBezierTo(0, half * 0.3, half * 0.25, half * 0.1);
    cupPath.lineTo(half * 0.4, -half * 0.5);
    cupPath.close();
    canvas.drawPath(cupPath, stroke);
    // Stem
    canvas.drawLine(Offset(0, half * 0.15), Offset(0, half * 0.45), stroke);
    // Base
    canvas.drawLine(Offset(-half * 0.3, half * 0.45), Offset(half * 0.3, half * 0.45), stroke);
    // Handles
    final leftHandle = Path();
    leftHandle.moveTo(-half * 0.4, -half * 0.3);
    leftHandle.quadraticBezierTo(-half * 0.7, 0, -half * 0.35, half * 0.05);
    canvas.drawPath(leftHandle, stroke);
    final rightHandle = Path();
    rightHandle.moveTo(half * 0.4, -half * 0.3);
    rightHandle.quadraticBezierTo(half * 0.7, 0, half * 0.35, half * 0.05);
    canvas.drawPath(rightHandle, stroke);
  }

  // ══════════════════════════════════════════════════════════════════════════
  // 11. Kettlebell
  // ══════════════════════════════════════════════════════════════════════════
  void _drawKettlebell(Canvas canvas, double s, Paint stroke, Paint fill) {
    canvas.drawCircle(Offset(0, s * 0.12), s * 0.3, stroke);
    final handleRect = Rect.fromCenter(
      center: Offset(0, -s * 0.16),
      width: s * 0.34,
      height: s * 0.34,
    );
    canvas.drawArc(handleRect, math.pi, math.pi, false, stroke);
  }

  // ══════════════════════════════════════════════════════════════════════════
  // 12. Boxing glove
  // ══════════════════════════════════════════════════════════════════════════
  void _drawBoxingGlove(Canvas canvas, double s, Paint stroke, Paint fill) {
    final half = s / 2;
    // Main glove body (rounded)
    final glovePath = Path();
    glovePath.moveTo(-half * 0.1, -half * 0.5);
    glovePath.quadraticBezierTo(half * 0.6, -half * 0.6, half * 0.5, 0);
    glovePath.quadraticBezierTo(half * 0.45, half * 0.4, 0, half * 0.3);
    glovePath.quadraticBezierTo(-half * 0.4, half * 0.25, -half * 0.35, 0);
    glovePath.quadraticBezierTo(-half * 0.4, -half * 0.3, -half * 0.1, -half * 0.5);
    canvas.drawPath(glovePath, stroke);
    // Thumb
    final thumbPath = Path();
    thumbPath.moveTo(-half * 0.25, -half * 0.1);
    thumbPath.quadraticBezierTo(-half * 0.55, -half * 0.15, -half * 0.35, half * 0.1);
    canvas.drawPath(thumbPath, stroke);
    // Wrist
    canvas.drawLine(Offset(-half * 0.1, half * 0.3), Offset(-half * 0.15, half * 0.55), stroke);
    canvas.drawLine(Offset(0, half * 0.3), Offset(-half * 0.05, half * 0.55), stroke);
  }

  @override
  bool shouldRepaint(covariant _FitnessPatternPainter oldDelegate) =>
      oldDelegate.color != color;
}
