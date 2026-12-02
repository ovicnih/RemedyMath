import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/app_sizes.dart';
import '../../core/app_text_styles.dart';
import 'neo_card.dart';
import 'pill.dart';

/// Baris riwayat sesi Neo-Brutalism: kotak skor skala aman, info sesi, aksi cepat.
class SessionTile extends StatelessWidget {
  const SessionTile({
    super.key,
    required this.title,
    required this.dateLabel,
    required this.subtitle,
    required this.score,
    required this.passed,
    this.onAction,
  });

  final String title;
  final String dateLabel;
  final String subtitle;
  final int score;
  final bool passed;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final Color tone = passed ? AppColors.accentGreen : AppColors.accentPink;

    return NeoCard(
      onTap: onAction,
      semanticLabel: '$title, skor $score dari 100, ${passed ? 'tuntas' : 'perlu perbaikan'}',
      padding: const EdgeInsets.all(AppSizes.spaceMd),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          DecoratedBox(
            decoration: BoxDecoration(
              color: tone,
              borderRadius: AppSizes.radius(AppSizes.radiusChip),
              border: Border.all(
                color: AppColors.ink,
                width: AppSizes.borderThin,
              ),
            ),
            child: SizedBox(
              width: 52,
              height: 52,
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.spaceXs),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Text(
                        '$score',
                        style: AppTextStyles.titleMd.copyWith(height: 1.0),
                      ),
                      const Text('/100', style: AppTextStyles.caption),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSizes.spaceMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleSm,
                ),
                const SizedBox(height: 2),
                Text(
                  '$dateLabel · $subtitle',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelSm.copyWith(
                    color: AppColors.inkMuted,
                  ),
                ),
                const SizedBox(height: AppSizes.spaceSm),
                Wrap(
                  spacing: AppSizes.spaceXs,
                  runSpacing: AppSizes.spaceXs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Pill(
                      label: passed ? 'Tuntas' : 'Perlu perbaikan',
                      icon: passed ? Icons.check_circle_outline : Icons.refresh,
                      background: passed
                          ? AppColors.surfaceWarm
                          : AppColors.accentPink,
                      bordered: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (onAction != null) ...<Widget>[
            const SizedBox(width: AppSizes.spaceSm),
            ExcludeSemantics(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.surfaceWarm,
                  borderRadius: AppSizes.radius(AppSizes.radiusChip),
                  border: Border.all(
                    color: AppColors.ink,
                    width: AppSizes.borderThin,
                  ),
                ),
                child: const Padding(
                  padding: EdgeInsets.all(AppSizes.spaceSm),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                    color: AppColors.ink,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
