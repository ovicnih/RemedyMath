import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/app_motion.dart';
import '../../core/app_text_styles.dart';

/// Ring gauge 270° Neo-Brutalist native (`CustomPainter`, tanpa Timer).
class NeoArcGauge extends StatelessWidget {
  const NeoArcGauge({
    super.key,
    required this.fraction,
    required this.centerValue,
    this.centerSuffix = '',
    this.size = 94,
    this.semanticLabel,
  });

  final double? fraction;
  final String centerValue;
  final String centerSuffix;
  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final double target = (fraction ?? 0.0).clamp(0.0, 1.0);
    final Widget centerLabel = Center(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                centerValue,
                style: AppTextStyles.statNumber.copyWith(height: 1.0),
              ),
              if (centerSuffix.isNotEmpty)
                Text(
                  centerSuffix,
                  style: AppTextStyles.caption.copyWith(color: AppColors.ink),
                ),
            ],
          ),
        ),
      ),
    );

    final Duration fillDuration =
        AppMotion.of(context, AppMotion.progressFill);
    final double resolvedTarget = fraction == null ? 0.0 : target;

    return Semantics(
      label: semanticLabel ?? '$centerValue$centerSuffix',
      excludeSemantics: true,
      child: RepaintBoundary(
        child: SizedBox(
          width: size,
          height: size,
          child: fillDuration == Duration.zero
              ? CustomPaint(
                  size: Size.square(size),
                  painter: _ArcGaugePainter(fraction: resolvedTarget),
                  child: centerLabel,
                )
              : TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0.0, end: resolvedTarget),
                  duration: fillDuration,
                  curve: AppMotion.easeOut,
                  child: centerLabel,
                  builder: (_, double animatedFraction, Widget? child) =>
                      CustomPaint(
                    size: Size.square(size),
                    painter: _ArcGaugePainter(fraction: animatedFraction),
                    child: child,
                  ),
                ),
        ),
      ),
    );
  }
}

class _ArcGaugePainter extends CustomPainter {
  const _ArcGaugePainter({required this.fraction});

  final double fraction;

  static const double _strokeWidth = 9.0;
  static final Paint _trackPaint = Paint()
    ..color = AppColors.ink.withValues(alpha: 0.28)
    ..style = PaintingStyle.stroke
    ..strokeWidth = _strokeWidth
    ..strokeCap = StrokeCap.round;

  static final Paint _fillPaint = Paint()
    ..color = AppColors.ink
    ..style = PaintingStyle.stroke
    ..strokeWidth = _strokeWidth
    ..strokeCap = StrokeCap.round;

  @override
  void paint(Canvas canvas, Size size) {
    const double startAngle = 135 * math.pi / 180;
    const double fullSweep = 270 * math.pi / 180;

    final Rect rect = const Offset(_strokeWidth / 2, _strokeWidth / 2) &
        Size(size.width - _strokeWidth, size.height - _strokeWidth);

    canvas.drawArc(rect, startAngle, fullSweep, false, _trackPaint);

    if (fraction > 0.005) {
      canvas.drawArc(rect, startAngle, fullSweep * fraction, false, _fillPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ArcGaugePainter oldDelegate) =>
      oldDelegate.fraction != fraction;
}

/// Chart mini batang vertikal penguasaan sub-konsep dengan garis ambang 60%.
class NeoMiniBarChart extends StatelessWidget {
  const NeoMiniBarChart({
    super.key,
    required this.values,
    this.height = 52,
    this.masteryThreshold = 0.6,
    this.semanticLabel,
  });

  final List<double> values;
  final double height;
  final double masteryThreshold;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final int masteredCount =
        values.where((double v) => v >= masteryThreshold).length;
    final String defaultSemantic = values.isEmpty
        ? 'Belum ada data penguasaan sub-konsep'
        : '$masteredCount dari ${values.length} sub-konsep mencapai batas tuntas';

    final Duration fillDuration =
        AppMotion.of(context, AppMotion.progressFill);

    return Semantics(
      label: semanticLabel ?? defaultSemantic,
      excludeSemantics: true,
      child: RepaintBoundary(
        child: SizedBox(
          width: double.infinity,
          height: height,
          child: fillDuration == Duration.zero
              ? CustomPaint(
                  painter: _MiniBarPainter(
                    values: values,
                    progress: 1.0,
                    threshold: masteryThreshold,
                  ),
                )
              : TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0.0, end: 1.0),
                  duration: fillDuration,
                  curve: AppMotion.easeOut,
                  builder: (_, double progress, __) => CustomPaint(
                    painter: _MiniBarPainter(
                      values: values,
                      progress: progress,
                      threshold: masteryThreshold,
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

class _MiniBarPainter extends CustomPainter {
  const _MiniBarPainter({
    required this.values,
    required this.progress,
    required this.threshold,
  });

  final List<double> values;
  final double progress;
  final double threshold;

  static final Paint _trackPaint = Paint()..color = AppColors.surfaceWarm;
  static final Paint _trackBorderPaint = Paint()
    ..color = AppColors.ink.withValues(alpha: 0.25)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.0;
  static final Paint _okPaint = Paint()..color = AppColors.ink;
  static final Paint _lowPaint = Paint()..color = AppColors.accentPink;
  static final Paint _lowBorderPaint = Paint()
    ..color = AppColors.ink
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5;
  static final Paint _emptyPaint = Paint()
    ..color = AppColors.ink.withValues(alpha: 0.22);
  static final Paint _thresholdPaint = Paint()
    ..color = AppColors.ink.withValues(alpha: 0.45)
    ..strokeWidth = 1.2;

  @override
  void paint(Canvas canvas, Size size) {
    final List<double> bars =
        values.isEmpty ? List<double>.filled(6, 0.16) : values;
    final int count = bars.length;
    const double gap = 6.0;
    final double totalGap = gap * (count - 1);
    final double barWidth = ((size.width - totalGap) / count).clamp(6.0, 14.0);
    final double usedWidth = barWidth * count + totalGap;
    final double startX = (size.width - usedWidth) / 2;
    const Radius radius = Radius.circular(4);

    // Garis putus-putus ambang ketuntasan (60%).
    final double thresholdY =
        (size.height * (1.0 - threshold)).clamp(2.0, size.height - 2.0);
    const double dash = 4.0;
    const double dashGap = 4.0;
    for (double x = 0; x < size.width; x += dash + dashGap) {
      canvas.drawLine(
        Offset(x, thresholdY),
        Offset(math.min(x + dash, size.width), thresholdY),
        _thresholdPaint,
      );
    }

    for (int i = 0; i < count; i++) {
      final double x = startX + i * (barWidth + gap);
      final RRect trackRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, 0, barWidth, size.height),
        radius,
      );
      canvas.drawRRect(trackRect, _trackPaint);
      canvas.drawRRect(trackRect, _trackBorderPaint);

      final double raw = bars[i].clamp(0.08, 1.0);
      final double barHeight = math.max(6.0, size.height * raw * progress);
      final RRect fillRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, size.height - barHeight, barWidth, barHeight),
        radius,
      );

      if (values.isEmpty) {
        canvas.drawRRect(fillRect, _emptyPaint);
      } else if (bars[i] >= threshold) {
        canvas.drawRRect(fillRect, _okPaint);
      } else {
        canvas.drawRRect(fillRect, _lowPaint);
        canvas.drawRRect(fillRect, _lowBorderPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MiniBarPainter oldDelegate) =>
      !listEquals(oldDelegate.values, values) ||
      oldDelegate.progress != progress ||
      oldDelegate.threshold != threshold;
}
