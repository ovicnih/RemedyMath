part of 'quiz_page.dart';

/// Navigator soal dengan target sentuh >= 48dp, penanda aktif, dan indikator
/// status non-warna (ikon centang kecil untuk terjawab meski ditandai ragu).
class _QuestionNavigator extends StatelessWidget {
  const _QuestionNavigator({
    required this.total,
    required this.index,
    required this.answers,
    required this.flags,
    required this.onSelect,
  });

  final int total;
  final int index;
  final List<int?> answers;
  final List<bool> flags;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return NeoCard(
      color: AppColors.surface,
      padding: const EdgeInsets.all(AppSizes.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle(
            'Navigasi Soal',
            icon: Icons.grid_view_rounded,
            iconBackground: AppColors.surfaceWarm,
          ),
          const SizedBox(height: AppSizes.spaceMd),
          Wrap(
            spacing: AppSizes.spaceSm,
            runSpacing: AppSizes.spaceSm,
            children: <Widget>[
              for (int i = 0; i < total; i++)
                _NavigatorTile(
                  number: i + 1,
                  active: i == index,
                  answered: answers[i] != null,
                  flagged: flags[i],
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onSelect(i);
                  },
                ),
            ],
          ),
          const SizedBox(height: AppSizes.spaceMd),
          const Wrap(
            spacing: AppSizes.spaceMd,
            runSpacing: AppSizes.spaceXs,
            children: <Widget>[
              _NavLegendDot(color: AppColors.accentBlue, label: 'Terjawab'),
              _NavLegendDot(color: AppColors.accentPink, label: 'Ragu-ragu'),
              _NavLegendDot(
                color: AppColors.surfaceWarm,
                label: 'Aktif',
                showActiveRing: true,
              ),
              _NavLegendDot(color: AppColors.surfaceWarm, label: 'Kosong'),
            ],
          ),
        ],
      ),
    );
  }
}

class _NavigatorTile extends StatelessWidget {
  const _NavigatorTile({
    required this.number,
    required this.active,
    required this.answered,
    required this.flagged,
    required this.onTap,
  });

  final int number;
  final bool active;
  final bool answered;
  final bool flagged;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color fill = flagged
        ? AppColors.accentPink
        : (answered ? AppColors.accentBlue : AppColors.surfaceWarm);

    final Duration tileDuration = AppMotion.of(context, AppMotion.optionSelect);

    return Semantics(
      button: true,
      selected: active,
      label: 'Soal $number'
          '${flagged ? ', ragu-ragu' : ''}'
          '${answered ? ', terjawab' : ', kosong'}',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: AppSizes.radius(AppSizes.radiusChip),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: AnimatedContainer(
            duration: tileDuration,
            curve: AppMotion.easeOut,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.spaceSm,
              vertical: AppSizes.spaceXs,
            ),
            decoration: BoxDecoration(
              color: fill,
              borderRadius: AppSizes.radius(AppSizes.radiusChip),
              border: Border.all(
                color: AppColors.ink,
                width: AppSizes.borderThick,
              ),
              boxShadow: active ? AppSizes.shadowSmall : null,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  '$number',
                  style: AppTextStyles.titleSm.copyWith(
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
                if (active || (flagged && answered))
                  AnimatedScale(
                    scale: active ? 1.0 : 0.45,
                    duration: tileDuration,
                    curve: AppMotion.easeOut,
                    child: Container(
                      margin: const EdgeInsets.only(top: 2),
                      width: 16,
                      height: 3,
                      decoration: BoxDecoration(
                        color: AppColors.ink,
                        borderRadius: AppSizes.radius(AppSizes.radiusPill),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavLegendDot extends StatelessWidget {
  const _NavLegendDot({
    required this.color,
    required this.label,
    this.showActiveRing = false,
  });

  final Color color;
  final String label;
  final bool showActiveRing;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ExcludeSemantics(
          child: Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: color,
              borderRadius: AppSizes.radius(4),
              border: Border.all(
                color: AppColors.ink,
                width: showActiveRing
                    ? AppSizes.borderThick
                    : AppSizes.borderHairline,
              ),
              boxShadow: showActiveRing
                  ? AppSizes.shadow(offset: const Offset(1.5, 1.5))
                  : null,
            ),
          ),
        ),
        const SizedBox(width: AppSizes.spaceXs),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(color: AppColors.inkMuted),
        ),
      ],
    );
  }
}

class _ChipActionButton extends StatelessWidget {
  const _ChipActionButton({
    required this.icon,
    required this.label,
    required this.active,
    required this.activeColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: AppSizes.radius(AppSizes.radiusChip),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: AnimatedContainer(
            duration: AppMotion.of(context, AppMotion.optionSelect),
            curve: AppMotion.easeOut,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.spaceMd,
              vertical: AppSizes.spaceXs,
            ),
            decoration: BoxDecoration(
              color: active ? activeColor : AppColors.surfaceWarm,
              borderRadius: AppSizes.radius(AppSizes.radiusChip),
              border: Border.all(
                color: AppColors.ink,
                width: AppSizes.borderThin,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(icon, size: 17, color: AppColors.ink),
                const SizedBox(width: AppSizes.spaceXs),
                Text(label, style: AppTextStyles.labelSm),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
