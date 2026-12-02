import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/app_constants.dart';
import '../../core/app_motion.dart';
import '../../core/app_sizes.dart';
import '../../core/app_text_styles.dart';
import '../../core/formatters.dart';
import '../../models/models.dart';

/// Grafik garis native [CustomPainter] untuk perkembangan kemampuan IRT (θ).
///
/// Menampilkan rentang `-3.0` hingga `+3.0`, garis ambang ketuntasan putus-putus
/// `θ >= 0.0`, area isi halus, titik sesi bernomor, dan label angka tabular.
class ThetaTrendChart extends StatelessWidget {
  const ThetaTrendChart({
    super.key,
    required this.points,
    required this.normalizeTheta,
    this.masteryThreshold = AppConstants.masteryTheta,
    this.height = 192,
  });

  final List<ThetaPoint> points;
  final double Function(double theta) normalizeTheta;
  final double masteryThreshold;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) return const SizedBox.shrink();

    final ThetaPoint first = points.first;
    final ThetaPoint latest = points.last;
    final String status = latest.theta >= masteryThreshold
        ? 'memenuhi ambang tuntas'
        : 'perlu pendampingan';
    final String summary = 'Grafik perkembangan kemampuan theta dengan '
        '${points.length} pengukuran, dari ${Formatters.theta(first.theta)} '
        'menjadi ${Formatters.theta(latest.theta)} ($status).';
    final Duration duration = AppMotion.of(context, AppMotion.progressFill);
    final TextScaler scaler =
        MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.35);

    Widget buildPaint(double progress) => CustomPaint(
          painter: _ThetaTrendPainter(
            points: points,
            normalizeTheta: normalizeTheta,
            masteryThreshold: masteryThreshold,
            progress: progress,
            textScaler: scaler,
          ),
        );

    return Semantics(
      label: summary,
      readOnly: true,
      excludeSemantics: true,
      child: RepaintBoundary(
        child: Container(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.spaceSm,
            AppSizes.spaceMd,
            AppSizes.spaceSm,
            AppSizes.spaceSm,
          ),
          decoration: BoxDecoration(
            color: AppColors.surfaceWarm,
            borderRadius: AppSizes.radius(AppSizes.radiusChip),
            border: Border.all(
              color: AppColors.ink,
              width: AppSizes.borderThin,
            ),
          ),
          child: SizedBox(
            height: height,
            width: double.infinity,
            child: duration == Duration.zero
                ? buildPaint(1.0)
                : TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0.0, end: 1.0),
                    duration: duration,
                    curve: AppMotion.easeOut,
                    builder: (_, double progress, __) => buildPaint(progress),
                  ),
          ),
        ),
      ),
    );
  }
}

class _ThetaTrendPainter extends CustomPainter {
  const _ThetaTrendPainter({
    required this.points,
    required this.normalizeTheta,
    required this.masteryThreshold,
    required this.progress,
    required this.textScaler,
  });

  final List<ThetaPoint> points;
  final double Function(double theta) normalizeTheta;
  final double masteryThreshold;
  final double progress;
  final TextScaler textScaler;

  static final Paint _gridPaint = Paint()
    ..color = AppColors.inkMuted.withValues(alpha: 0.25)
    ..strokeWidth = 1;
  static final Paint _threshPaint = Paint()
    ..color = AppColors.inkMuted
    ..strokeWidth = 1.5;
  static final Paint _areaPaint = Paint()
    ..color = AppColors.accentBlue.withValues(alpha: 0.22)
    ..style = PaintingStyle.fill;
  static final Paint _linePaint = Paint()
    ..color = AppColors.ink
    ..strokeWidth = 2.5
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..style = PaintingStyle.stroke;
  static final Paint _refPaint = Paint()
    ..color = AppColors.inkMuted
    ..strokeWidth = 1.5;
  static final Paint _labelBackPaint = Paint()
    ..color = AppColors.surfaceWarm.withValues(alpha: 0.92);
  static final Paint _dotFillPaint = Paint()..style = PaintingStyle.fill;
  static final Paint _dotBorderPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.2;
  static final Paint _innerDotPaint = Paint()..style = PaintingStyle.fill;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty || size.width <= 0 || size.height <= 0) return;

    final double scaleFactor = textScaler.scale(1.0);
    final double padLeft = 42 + (scaleFactor - 1.0) * 14;
    const double padRight = 18;
    final double padTop = 24 + (scaleFactor - 1.0) * 8;
    final double padBottom = 26 + (scaleFactor - 1.0) * 10;
    final double plotW = math.max(1.0, size.width - padLeft - padRight);
    final double plotH = math.max(1.0, size.height - padTop - padBottom);

    double yForTheta(double theta) {
      final double norm = normalizeTheta(theta);
      return padTop + plotH * (1.0 - norm);
    }

    // Garis kisi horizontal ringan (+2.0, 0.0, -2.0) + label skala rata kanan.
    for (final double tick in const <double>[2.0, 0.0, -2.0]) {
      final double y = yForTheta(tick);
      if (tick != masteryThreshold) {
        canvas.drawLine(
          Offset(padLeft, y),
          Offset(padLeft + plotW, y),
          _gridPaint,
        );
      }
      final String tickText = tick > 0 ? '+2.0' : tick.toStringAsFixed(1);
      final TextPainter tp = _measure(
        tickText,
        AppTextStyles.caption.copyWith(
          color: AppColors.inkMuted,
          fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
        ),
      );
      tp.paint(
        canvas,
        Offset(math.max(0.0, padLeft - 6 - tp.width), y - tp.height / 2),
      );
      tp.dispose();
    }

    // Garis ambang batas tuntas θ >= 0.0 (putus-putus).
    final double threshY = yForTheta(masteryThreshold);
    _drawDashedLine(
      canvas,
      Offset(padLeft, threshY),
      Offset(padLeft + plotW, threshY),
      _threshPaint,
    );

    // Hitung koordinat titik.
    final List<Offset> coords = <Offset>[];
    for (int i = 0; i < points.length; i++) {
      final double x = points.length == 1
          ? padLeft + plotW / 2
          : padLeft + plotW * (i / (points.length - 1));
      final double y = yForTheta(points[i].theta);
      coords.add(Offset(x, y));
    }

    // Clip persis ke progres horizontal saat animasi menyapu kurva.
    final double sweepX = padLeft + plotW * progress.clamp(0.0, 1.0);
    canvas.save();
    canvas.clipRect(
      Rect.fromLTRB(padLeft - 8, 0, sweepX + 4, size.height),
    );

    if (coords.length >= 2) {
      final Path linePath = Path()..moveTo(coords.first.dx, coords.first.dy);
      for (int i = 1; i < coords.length; i++) {
        linePath.lineTo(coords[i].dx, coords[i].dy);
      }

      final Path areaPath = Path.from(linePath)
        ..lineTo(coords.last.dx, padTop + plotH)
        ..lineTo(coords.first.dx, padTop + plotH)
        ..close();

      canvas.drawPath(areaPath, _areaPaint);
      canvas.drawPath(linePath, _linePaint);
    } else {
      final Offset single = coords.first;
      _drawDashedLine(
        canvas,
        Offset(single.dx, single.dy),
        Offset(single.dx, threshY),
        _refPaint,
      );
    }
    canvas.restore();

    for (int i = 0; i < coords.length; i++) {
      final double pointFrac =
          coords.length <= 1 ? 0.0 : i / (coords.length - 1);
      final double pointAlpha = progress >= 0.999
          ? 1.0
          : ((progress - pointFrac * 0.85) / 0.15).clamp(0.0, 1.0);
      if (pointAlpha <= 0.02) continue;

      final Offset pt = coords[i];
      final double theta = points[i].theta;
      final bool isLatest = i == coords.length - 1;
      final bool mastered = theta >= masteryThreshold;
      final double r = isLatest ? 6.5 : 5.0;

      _dotFillPaint.color =
          (mastered ? AppColors.accentGreen : AppColors.accentBlue)
              .withValues(alpha: pointAlpha);
      _dotBorderPaint.color = AppColors.ink.withValues(alpha: pointAlpha);

      canvas.drawCircle(pt, r, _dotFillPaint);
      canvas.drawCircle(pt, r, _dotBorderPaint);
      if (mastered) {
        // Pembeda geometris (bukan warna semata): titik tengah pada sesi tuntas.
        _innerDotPaint.color = AppColors.ink.withValues(alpha: pointAlpha);
        canvas.drawCircle(pt, 2.0, _innerDotPaint);
      }

      // Nilai theta: hindari benturan jika jumlah titik rapat (mis. 7-8).
      final bool skipSecondLast = coords.length > 6 &&
          i == coords.length - 2 &&
          (coords.last.dx - pt.dx) < 34;
      final bool drawValue = !skipSecondLast &&
          (coords.length <= 6 || i == 0 || isLatest || i % 2 == 0);

      if (drawValue) {
        final String label = theta.toStringAsFixed(1);
        final TextPainter tp = _measure(
          label,
          AppTextStyles.caption.copyWith(
            fontWeight: FontWeight.w900,
            color: AppColors.ink.withValues(alpha: pointAlpha),
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          ),
        );
        final double tx = (pt.dx - tp.width / 2).clamp(
          padLeft,
          size.width - tp.width - 2,
        );
        final bool preferBelow = theta < masteryThreshold &&
            (pt.dy + r + tp.height + 6) < (size.height - padBottom);
        final double ty = preferBelow
            ? pt.dy + r + 4
            : math.max(2.0, pt.dy - r - tp.height - 4);
        final RRect backPill = RRect.fromRectAndRadius(
          Rect.fromLTWH(tx - 3, ty - 1, tp.width + 6, tp.height + 2),
          const Radius.circular(4),
        );
        canvas.drawRRect(backPill, _labelBackPaint);
        tp.paint(canvas, Offset(tx, ty));
        tp.dispose();
      }

      // Label indeks sesi di sumbu X (#1, #2, ...).
      final TextPainter xp = _measure(
        '#${i + 1}',
        AppTextStyles.caption.copyWith(
          color: AppColors.inkMuted.withValues(alpha: pointAlpha),
          fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
        ),
      );
      final double xx = (pt.dx - xp.width / 2).clamp(
        padLeft,
        size.width - xp.width - 2,
      );
      xp.paint(canvas, Offset(xx, size.height - xp.height - 2));
      xp.dispose();
    }
  }

  void _drawDashedLine(
    Canvas canvas,
    Offset start,
    Offset end,
    Paint paint,
  ) {
    const double dash = 5;
    const double gap = 4;
    final double total = (end - start).distance;
    if (total <= 0) return;
    final Offset dir = (end - start) / total;
    double dist = 0;
    while (dist < total) {
      final double segEnd = math.min(dist + dash, total);
      canvas.drawLine(start + dir * dist, start + dir * segEnd, paint);
      dist += dash + gap;
    }
  }

  TextPainter _measure(String text, TextStyle style) {
    final TextPainter tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
      maxLines: 1,
    )..layout();
    return tp;
  }

  @override
  bool shouldRepaint(covariant _ThetaTrendPainter old) {
    if (old.progress != progress ||
        old.masteryThreshold != masteryThreshold ||
        old.textScaler != textScaler ||
        old.normalizeTheta != normalizeTheta ||
        old.points.length != points.length) {
      return true;
    }
    for (int i = 0; i < points.length; i++) {
      if (old.points[i].theta != points[i].theta ||
          old.points[i].label != points[i].label) {
        return true;
      }
    }
    return false;
  }
}
