import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/app_sizes.dart';
import '../../core/app_text_styles.dart';
import 'neo_card.dart';

/// Tampilan kosong Neo-Brutalism: stamp ikon berbingkai, judul, dan pesan.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return NeoCard(
      color: AppColors.surface,
      padding: const EdgeInsets.all(AppSizes.spaceXl),
      child: Column(
        children: <Widget>[
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.accentViolet,
              borderRadius: AppSizes.radius(AppSizes.radiusChip),
              border: Border.all(
                color: AppColors.ink,
                width: AppSizes.borderThin,
              ),
              boxShadow: AppSizes.shadowSmall,
            ),
            child: SizedBox(
              width: 52,
              height: 52,
              child: Icon(icon, size: 26, color: AppColors.ink),
            ),
          ),
          const SizedBox(height: AppSizes.spaceMd),
          Text(title, textAlign: TextAlign.center, style: AppTextStyles.titleMd),
          const SizedBox(height: AppSizes.spaceXs),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMd.copyWith(color: AppColors.inkMuted),
          ),
          if (action != null) ...<Widget>[
            const SizedBox(height: AppSizes.spaceLg),
            action!,
          ],
        ],
      ),
    );
  }
}
