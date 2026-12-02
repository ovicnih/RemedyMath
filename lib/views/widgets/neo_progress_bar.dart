import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/app_motion.dart';
import '../../core/app_sizes.dart';

/// Progress bar Neo-Brutalism animasi halus dengan semantik persentase.
class NeoProgressBar extends StatelessWidget {
  const NeoProgressBar({
    super.key,
    required this.value,
    this.height = 14,
    this.width = double.infinity,
    this.color = AppColors.accentYellow,
    this.trackColor = AppColors.surfaceWarm,
    this.duration = AppMotion.progressFill,
    this.semanticLabel,
  });

  final double? value;
  final double height;
  final double width;
  final Color color;
  final Color trackColor;
  final Duration duration;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final double raw = value ?? 0;
    final double target = raw.isNaN ? 0 : raw.clamp(0.0, 1.0);
    final BorderRadius outerRadius = AppSizes.radius(AppSizes.radiusPill);

    return Semantics(
      label: semanticLabel ?? 'Progres',
      value: '${(target * 100).round()}%',
      excludeSemantics: true,
      child: SizedBox(
        width: width,
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: trackColor,
            borderRadius: outerRadius,
            border: Border.all(
              color: AppColors.ink,
              width: AppSizes.borderThin,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: ClipRRect(
              borderRadius: outerRadius,
              child: AppMotion.of(context, duration) == Duration.zero
                  ? _buildFill(target)
                  : TweenAnimationBuilder<double>(
                      tween: Tween<double>(end: target),
                      duration: AppMotion.of(context, duration),
                      curve: AppMotion.easeOut,
                      builder: (_, double fraction, __) => _buildFill(fraction),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFill(double fraction) {
    if (fraction <= 0.001) {
      return const SizedBox.expand();
    }
    return Align(
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: fraction,
        heightFactor: 1.0,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            border: fraction < 0.99
                ? const Border(
                    right: BorderSide(
                      color: AppColors.ink,
                      width: AppSizes.borderThin,
                    ),
                  )
                : null,
          ),
        ),
      ),
    );
  }
}
