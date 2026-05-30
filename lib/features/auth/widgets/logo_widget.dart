import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';

/// Reusable Radio Gym logo drawn entirely with code (no image assets).
///
/// Supports two layout modes:
/// - [LogoMode.full]: vertical layout for splash / login (larger).
/// - [LogoMode.compact]: horizontal layout for headers / inner screens.
enum LogoMode { full, compact }

class LogoWidget extends StatelessWidget {
  const LogoWidget({
    super.key,
    this.mode = LogoMode.full,
    this.size,
  });

  final LogoMode mode;

  /// Override the base size. Defaults to 120 for full, 48 for compact.
  final double? size;

  @override
  Widget build(BuildContext context) {
    return mode == LogoMode.full ? _buildFull() : _buildCompact();
  }

  // ── Full (vertical) layout ───────────────────────────────────────────────

  Widget _buildFull() {
    final baseSize = size ?? 120.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _LogoMark(size: baseSize),
        const SizedBox(height: 12),
        Text(
          'RADIO GYM',
          style: GoogleFonts.dmSans(
            fontSize: baseSize * 0.22,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
            letterSpacing: 3,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'ELITE PERFORMANCE',
          style: GoogleFonts.dmMono(
            fontSize: baseSize * 0.1,
            fontWeight: FontWeight.w400,
            color: AppColors.primary,
            letterSpacing: 2.5,
          ),
        ),
      ],
    );
  }

  // ── Compact (horizontal) layout ──────────────────────────────────────────

  Widget _buildCompact() {
    final baseSize = size ?? 48.0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _LogoMark(size: baseSize),
        const SizedBox(width: 10),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'RADIO\nGYM',
              style: GoogleFonts.dmSans(
                fontSize: baseSize * 0.32,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
                letterSpacing: 2,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'ELITE PERFORMANCE',
              style: GoogleFonts.dmMono(
                fontSize: baseSize * 0.15,
                fontWeight: FontWeight.w400,
                color: AppColors.primary,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// The stylized "RG" logo mark drawn with CustomPaint.
///
/// Resembles a bold "R" merging into a "G" with a signal / heartbeat line
/// accent, rendered in lime green on transparent background.
class _LogoMark extends StatelessWidget {
  const _LogoMark({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        size: Size(size, size),
        painter: _LogoMarkPainter(),
      ),
    );
  }
}

class _LogoMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final strokePaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.045
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.fill;

    // ── Draw the "R" shape ─────────────────────────────────────────────────
    // Vertical stem of R
    final rStemX = w * 0.22;
    canvas.drawLine(
      Offset(rStemX, h * 0.15),
      Offset(rStemX, h * 0.85),
      strokePaint,
    );

    // R bump (half-circle on top right)
    final rBumpPath = Path();
    rBumpPath.moveTo(rStemX, h * 0.15);
    rBumpPath.lineTo(w * 0.38, h * 0.15);
    rBumpPath.quadraticBezierTo(w * 0.58, h * 0.15, w * 0.58, h * 0.32);
    rBumpPath.quadraticBezierTo(w * 0.58, h * 0.48, w * 0.38, h * 0.48);
    rBumpPath.lineTo(rStemX, h * 0.48);
    canvas.drawPath(rBumpPath, strokePaint);

    // R diagonal leg
    canvas.drawLine(
      Offset(w * 0.38, h * 0.48),
      Offset(w * 0.55, h * 0.68),
      strokePaint,
    );

    // ── Draw the "G" shape ─────────────────────────────────────────────────
    // G arc
    final gCenterX = w * 0.62;
    final gCenterY = h * 0.52;
    final gRadius = w * 0.28;

    final gRect = Rect.fromCircle(center: Offset(gCenterX, gCenterY), radius: gRadius);
    // Draw arc from about -60 degrees to 280 degrees (leaving a gap on the right)
    canvas.drawArc(
      gRect,
      -1.0, // start angle
      4.8, // sweep angle (~275 degrees)
      false,
      strokePaint,
    );

    // G horizontal bar
    canvas.drawLine(
      Offset(gCenterX, gCenterY),
      Offset(gCenterX + gRadius, gCenterY),
      strokePaint,
    );

    // ── Heartbeat / signal accent ──────────────────────────────────────────
    final signalPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.03
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final signalPath = Path();
    signalPath.moveTo(w * 0.55, h * 0.12);
    signalPath.lineTo(w * 0.62, h * 0.12);
    signalPath.lineTo(w * 0.66, h * 0.04);
    signalPath.lineTo(w * 0.72, h * 0.20);
    signalPath.lineTo(w * 0.76, h * 0.08);
    signalPath.lineTo(w * 0.80, h * 0.12);
    signalPath.lineTo(w * 0.88, h * 0.12);
    canvas.drawPath(signalPath, signalPaint);

    // Small dot at the end of the signal
    canvas.drawCircle(
      Offset(w * 0.88, h * 0.12),
      w * 0.02,
      fillPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
