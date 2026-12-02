import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_colors.dart';
import '../../core/app_motion.dart';
import '../../core/app_sizes.dart';
import '../../core/app_text_styles.dart';
import 'neo_card.dart';

/// Satu opsi jawaban pada halaman kuis, gaya Neo-Brutalism taktil.
///
/// Outline tetap [AppColors.ink] dengan ketebalan konstan (`borderThick`)
/// agar tidak ada pergeseran layout 1dp dan batas kontras >= 3:1 (WCAG 1.4.11).
class AnswerOption extends StatelessWidget {
  const AnswerOption({
    super.key,
    required this.letter,
    required this.text,
    required this.selected,
    this.onTap,
  });

  final String letter;
  final String text;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Color cardBg = selected ? AppColors.accentBlue : AppColors.surface;
    final Color badge = selected ? AppColors.accentYellow : AppColors.surfaceWarm;

    return Semantics(
      button: onTap != null,
      selected: selected,
      label: 'Pilihan $letter, $text',
      excludeSemantics: true,
      child: NeoCard(
        onTap: onTap == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                onTap!();
              },
        color: cardBg,
        borderColor: AppColors.ink,
        borderWidth: AppSizes.borderThick,
        shadowOffset: AppSizes.shadowOffset,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.spaceLg,
          vertical: AppSizes.spaceMd,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 36),
          child: Row(
            children: <Widget>[
              _LetterBadge(letter: letter, color: badge),
              const SizedBox(width: AppSizes.spaceMd),
              Expanded(
                child: Text(
                  text,
                  style: AppTextStyles.labelStrong,
                ),
              ),
              const SizedBox(width: AppSizes.spaceMd),
              _RadioMark(selected: selected),
            ],
          ),
        ),
      ),
    );
  }
}

class _LetterBadge extends StatelessWidget {
  const _LetterBadge({required this.letter, required this.color});

  final String letter;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
      child: AnimatedContainer(
        duration: AppMotion.of(context, AppMotion.optionSelect),
        curve: AppMotion.easeOut,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.spaceXs + 2,
          vertical: AppSizes.spaceXs,
        ),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          borderRadius: AppSizes.radius(AppSizes.radiusChip),
          border: Border.all(color: AppColors.ink, width: AppSizes.borderThin),
        ),
        child: Text(
          letter,
          style: AppTextStyles.labelStrong.copyWith(fontSize: 15, height: 1.0),
        ),
      ),
    );
  }
}

class _RadioMark extends StatelessWidget {
  const _RadioMark({required this.selected});

  final bool selected;

  static const double _size = 20;
  static const double _dot = 10;

  @override
  Widget build(BuildContext context) {
    final Duration duration = AppMotion.of(context, AppMotion.optionSelect);
    return AnimatedContainer(
      duration: duration,
      curve: AppMotion.easeOut,
      width: _size,
      height: _size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.surface,
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? AppColors.ink : AppColors.radioBorder,
          width: selected ? AppSizes.borderThin : AppSizes.borderHairline,
        ),
      ),
      child: AnimatedScale(
        scale: selected ? 1.0 : 0.5,
        duration: duration,
        curve: AppMotion.easeOut,
        child: AnimatedOpacity(
          opacity: selected ? 1.0 : 0.0,
          duration: duration,
          curve: AppMotion.easeOut,
          child: Container(
            width: _dot,
            height: _dot,
            decoration: const BoxDecoration(
              color: AppColors.ink,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}
