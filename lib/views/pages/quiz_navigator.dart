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
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.spaceSm,
              vertical: AppSizes.spaceXs,
            ),
            decoration: BoxDecoration(
              color: fill,
              borderRadius: AppSizes.radius(AppSizes.radiusChip),
              border: Border.all(
                color: AppColors.ink,
                width: active ? AppSizes.borderThick : AppSizes.borderThin,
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
                  Container(
                    margin: const EdgeInsets.only(top: 2),
                    width: active ? 16 : 6,
                    height: 3,
                    decoration: BoxDecoration(
                      color: AppColors.ink,
                      borderRadius: AppSizes.radius(AppSizes.radiusPill),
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
