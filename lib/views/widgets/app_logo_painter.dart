import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/app_colors.dart';

/// Vector painter untuk logo utama RemedyMath (kotak membulat lime `#E2F16D`,
/// huruf geometrik `R`, tanda `+` terintegrasi, dan satu outline hitam tegas).
///
/// Menggambar langsung di Canvas menggunakan vektor agar logo tetap tajam
/// di segala ukuran (32dp–80dp+) tanpa artefak downscale raster atau garis ganda.
class RemedyLogoPainter extends CustomPainter {
  const RemedyLogoPainter({
    required this.bordered,
    required this.strokeWidth,
  });

  final bool bordered;
  final double strokeWidth;

  static final Paint _limeFillPaint = Paint()
    ..color = AppColors.logoLime
    ..style = PaintingStyle.fill
    ..isAntiAlias = true;

  static final Paint _inkFillPaint = Paint()
    ..color = AppColors.ink
    ..style = PaintingStyle.fill
    ..isAntiAlias = true;

  static final Paint _counterFillPaint = Paint()
    ..color = AppColors.logoCounter
    ..style = PaintingStyle.fill
    ..isAntiAlias = true;

  static final Paint _strokePaint = Paint()
    ..color = AppColors.ink
    ..style = PaintingStyle.stroke
    ..isAntiAlias = true;

  @override
  void paint(Canvas canvas, Size size) {
    final double side = math.min(size.width, size.height);
    if (side <= 0) return;

    final double effectiveStroke = bordered ? strokeWidth : 0.0;
    final double halfStroke = effectiveStroke / 2.0;
    final double outerRadius = side * 0.22;
    final RRect bgRRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        halfStroke,
        halfStroke,
        math.max(0.0, side - effectiveStroke),
        math.max(0.0, side - effectiveStroke),
      ),
      Radius.circular(math.max(0.0, outerRadius - halfStroke)),
    );

    canvas.drawRRect(bgRRect, _limeFillPaint);

    // Peta koordinat SVG sumber (rentang kuning dalam 810×810, pusat 512,512)
    // langsung ke area isi di dalam outline agar presisi dan tanpa celah.
    final double innerSpan = math.max(1.0, side - effectiveStroke * 2.0);
    final double scale = innerSpan / 810.0;
    final double center = side / 2.0;
    double mx(double x) => center + (x - 512.0) * scale;
    double my(double y) => center + (y - 512.0) * scale;

    final Path rPath = Path()
      ..moveTo(mx(278), my(246))
      ..lineTo(mx(565), my(246))
      ..cubicTo(
        mx(710),
        my(246),
        mx(786),
        my(328),
        mx(786),
        my(456),
      )
      ..cubicTo(
        mx(786),
        my(561),
        mx(731),
        my(625),
        mx(635),
        my(651),
      )
      ..lineTo(mx(798), my(808))
      ..lineTo(mx(604), my(808))
      ..lineTo(mx(464), my(674))
      ..lineTo(mx(420), my(674))
      ..lineTo(mx(420), my(808))
      ..lineTo(mx(278), my(808))
      ..close();
    canvas.drawPath(rPath, _inkFillPaint);

    final Path counterPath = Path()
      ..moveTo(mx(420), my(365))
      ..lineTo(mx(558), my(365))
      ..cubicTo(
        mx(619),
        my(365),
        mx(648),
        my(397),
        mx(648),
        my(458),
      )
      ..cubicTo(
        mx(648),
        my(519),
        mx(616),
        my(548),
        mx(558),
        my(548),
      )
      ..lineTo(mx(420), my(548))
      ..close();
    canvas.drawPath(counterPath, _counterFillPaint);

    final Path plusPath = Path()
      ..moveTo(mx(526), my(405))
      ..lineTo(mx(550), my(405))
      ..lineTo(mx(550), my(440))
      ..lineTo(mx(585), my(440))
      ..lineTo(mx(585), my(464))
      ..lineTo(mx(550), my(464))
      ..lineTo(mx(550), my(499))
      ..lineTo(mx(526), my(499))
      ..lineTo(mx(526), my(464))
      ..lineTo(mx(491), my(464))
      ..lineTo(mx(491), my(440))
      ..lineTo(mx(526), my(440))
      ..close();
    canvas.drawPath(plusPath, _inkFillPaint);

    if (bordered && effectiveStroke > 0) {
      _strokePaint.strokeWidth = effectiveStroke;
      canvas.drawRRect(bgRRect, _strokePaint);
    }
  }

  @override
  bool shouldRepaint(covariant RemedyLogoPainter oldDelegate) =>
      oldDelegate.bordered != bordered ||
      oldDelegate.strokeWidth != strokeWidth;
}
