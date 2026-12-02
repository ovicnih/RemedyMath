import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/app_sizes.dart';
import '../../core/app_text_styles.dart';

/// Judul bagian dengan kotak stamp ikon Neo-Brutalist dan slot aksi kanan.
class SectionTitle extends StatelessWidget {
  const SectionTitle(
    this.title, {
    super.key,
    this.trailing,
    this.icon,
    this.style,
    this.iconBackground = AppColors.accentYellow,
  });

  final String title;
  final Widget? trailing;
  final IconData? icon;
  final TextStyle? style;
  final Color iconBackground;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        if (icon != null) ...<Widget>[
          ExcludeSemantics(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: iconBackground,
                borderRadius: AppSizes.radius(AppSizes.radiusChip),
                border: Border.all(
                  color: AppColors.ink,
                  width: AppSizes.borderThin,
                ),
              ),
              child: SizedBox(
                width: 28,
                height: 28,
                child: Icon(icon, size: 16, color: AppColors.ink),
              ),
            ),
          ),
          const SizedBox(width: AppSizes.spaceSm),
        ],
        Expanded(
          child: Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: style ?? AppTextStyles.titleMd,
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}
