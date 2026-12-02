import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/app_sizes.dart';
import '../../core/app_text_styles.dart';

/// Kotak ekspresi matematika pada kartu soal dan pembahasan.
class MathBox extends StatelessWidget {
  const MathBox(this.expression, {super.key});
  final String expression;

  @override
  Widget build(BuildContext context) {
    final bool isMultiLine = expression.contains('\n');
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.spaceLg,
        vertical: AppSizes.spaceMd,
      ),
      decoration: BoxDecoration(
        color: AppColors.accentYellow,
        borderRadius: AppSizes.radius(AppSizes.radiusCard),
        border: Border.all(color: AppColors.ink, width: AppSizes.borderThick),
        boxShadow: AppSizes.shadowCard,
      ),
      child: isMultiLine
          ? Text(
              expression,
              textAlign: TextAlign.center,
              style: AppTextStyles.mathFormula,
            )
          : Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  expression,
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.mathFormula,
                ),
              ),
            ),
    );
  }
}
