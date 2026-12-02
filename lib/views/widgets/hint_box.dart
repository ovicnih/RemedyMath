import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/app_sizes.dart';
import '../../core/app_text_styles.dart';

/// Kotak petunjuk soal editorial tanpa bayangan agar jelas sebagai catatan konsep.
class HintBox extends StatelessWidget {
  const HintBox(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.spaceMd),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: AppSizes.radius(AppSizes.radiusChip),
        border: Border.all(color: AppColors.ink, width: AppSizes.borderThin),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ExcludeSemantics(
            child: Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.accentGreen,
                borderRadius: AppSizes.radius(8),
                border: Border.all(
                  color: AppColors.ink,
                  width: AppSizes.borderThin,
                ),
              ),
              child: const Icon(
                Icons.lightbulb_outline,
                size: 16,
                color: AppColors.ink,
              ),
            ),
          ),
          const SizedBox(width: AppSizes.spaceMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'PETUNJUK',
                  style: AppTextStyles.eyebrow.copyWith(
                    color: AppColors.inkMuted,
                  ),
                ),
                const SizedBox(height: AppSizes.spaceXs),
                Text(text, style: AppTextStyles.labelMd),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
