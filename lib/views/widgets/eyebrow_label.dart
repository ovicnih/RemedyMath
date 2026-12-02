import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/app_sizes.dart';
import '../../core/app_text_styles.dart';

/// Sticker eyebrow Neo-Brutalism untuk pengategorian bagian/kartu.
class EyebrowLabel extends StatelessWidget {
  const EyebrowLabel({
    super.key,
    required this.label,
    this.color = AppColors.accentYellow,
    this.icon,
    this.uppercase = true,
    this.tilted = false,
  });

  final String label;
  final Color color;
  final IconData? icon;
  final bool uppercase;
  final bool tilted;

  @override
  Widget build(BuildContext context) {
    final Widget chip = DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: AppSizes.radius(AppSizes.radiusChip),
        border: Border.all(color: AppColors.ink, width: AppSizes.borderThin),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.spaceMd,
          vertical: 5,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(icon, size: 13, color: AppColors.ink),
              const SizedBox(width: AppSizes.spaceXs),
            ],
            Flexible(
              child: Text(
                uppercase ? label.toUpperCase() : label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.eyebrow,
              ),
            ),
          ],
        ),
      ),
    );

    if (!tilted) return chip;
    return Transform.rotate(angle: -0.025, child: chip);
  }
}
