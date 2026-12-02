part of 'progress_page.dart';

class _ThetaChartCard extends StatelessWidget {
  const _ThetaChartCard({
    required this.controller,
    required this.result,
    required this.history,
  });

  final AppController controller;
  final DiagnosticResult? result;
  final List<ThetaPoint> history;

  @override
  Widget build(BuildContext context) {
    final DiagnosticResult? r = result;
    return NeoCard(
      color: AppColors.surface,
      padding: const EdgeInsets.all(AppSizes.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SectionTitle(
            'Perkembangan Kemampuan (θ)',
            icon: Icons.show_chart_rounded,
            iconBackground: AppColors.accentBlue,
          ),
          const SizedBox(height: AppSizes.spaceMd),
          if (r == null) ...<Widget>[
            Text(
              'Belum ada data. Kerjakan tes diagnostik terlebih dahulu untuk '
              'melihat grafik perkembangan kemampuan θ.',
              style: AppTextStyles.bodyMd.copyWith(color: AppColors.inkMuted),
            ),
            const SizedBox(height: AppSizes.spaceMd),
            NeoButton(
              expand: true,
              color: AppColors.accentYellow,
              icon: Icons.play_arrow_rounded,
              label: 'Mulai Tes Diagnostik',
              onPressed: () => Flows.startDiagnostic(context),
            ),
          ] else ...<Widget>[
            ThetaTrendChart(
              points: history,
              normalizeTheta: controller.thetaFraction,
            ),
            const SizedBox(height: AppSizes.spaceMd),
            Wrap(
              spacing: AppSizes.spaceMd,
              runSpacing: AppSizes.spaceXs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                const _LegendChip(
                  color: AppColors.accentBlue,
                  label: 'Pendampingan (< 0.0)',
                ),
                const _LegendChip(
                  color: AppColors.accentGreen,
                  label: 'Mandiri (≥ 0.0)',
                  withInnerDot: true,
                ),
                _LegendDash(
                  label:
                      'Batas θ ≥ ${AppConstants.masteryTheta.toStringAsFixed(1)}',
                ),
              ],
            ),
            const SizedBox(height: AppSizes.spaceSm),
            Text(
              '${controller.history.length} pengukuran · terakhir '
              '${history.isEmpty ? '-' : history.last.label}',
              style: AppTextStyles.labelSm.copyWith(
                color: AppColors.inkMuted,
                fontFeatures: const <FontFeature>[
                  FontFeature.tabularFigures(),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LegendChip extends StatelessWidget {
  const _LegendChip({
    required this.color,
    required this.label,
    this.withInnerDot = false,
  });

  final Color color;
  final String label;
  final bool withInnerDot;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ExcludeSemantics(
          child: Container(
            width: 12,
            height: 12,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.ink,
                width: AppSizes.borderThin,
              ),
            ),
            child: withInnerDot
                ? Container(
                    width: 4,
                    height: 4,
                    decoration: const BoxDecoration(
                      color: AppColors.ink,
                      shape: BoxShape.circle,
                    ),
                  )
                : null,
          ),
        ),
        const SizedBox(width: AppSizes.spaceXs),
        Flexible(
          child: Text(
            label,
            style: AppTextStyles.caption.copyWith(color: AppColors.inkMuted),
          ),
        ),
      ],
    );
  }
}

class _LegendDash extends StatelessWidget {
  const _LegendDash({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ExcludeSemantics(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(width: 6, height: 2, color: AppColors.inkMuted),
              const SizedBox(width: 3),
              Container(width: 6, height: 2, color: AppColors.inkMuted),
            ],
          ),
        ),
        const SizedBox(width: AppSizes.spaceXs),
        Flexible(
          child: Text(
            label,
            style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w900),
          ),
        ),
      ],
    );
  }
}

class _SubConceptMasteryCard extends StatelessWidget {
  const _SubConceptMasteryCard({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final List<MapEntry<ConceptNode, double>> items =
        controller.subConceptMasteries;
    return NeoCard(
      color: AppColors.surface,
      padding: const EdgeInsets.all(AppSizes.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SectionTitle(
            'Penguasaan Sub-konsep',
            icon: Icons.hub_outlined,
            iconBackground: AppColors.accentGreen,
          ),
          const SizedBox(height: AppSizes.spaceMd),
          for (int i = 0; i < items.length; i++) ...<Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    items[i].key.shortTitle,
                    style: AppTextStyles.labelStrong,
                  ),
                ),
                const SizedBox(width: AppSizes.spaceSm),
                Text(
                  Formatters.percent(items[i].value),
                  style: AppTextStyles.labelMd.copyWith(
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.spaceXs),
            NeoProgressBar(
              value: items[i].value,
              height: 12,
              color: controller.isMasteryRatioMet(items[i].value)
                  ? AppColors.accentGreen
                  : AppColors.accentPink,
            ),
            if (i < items.length - 1) const SizedBox(height: AppSizes.spaceMd),
          ],
        ],
      ),
    );
  }
}

class _ProfileFooterCard extends StatelessWidget {
  const _ProfileFooterCard({required this.profile, required this.onReset});

  final UserProfile? profile;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final String meta = <String>[
      profile?.className ?? '',
      if ((profile?.school ?? '').isNotEmpty) profile!.school,
    ].where((String s) => s.isNotEmpty).join(' · ');

    return NeoCard(
      color: AppColors.surfaceWarm,
      borderWidth: AppSizes.borderThin,
      shadowOffset: AppSizes.shadowSmallOffset,
      padding: const EdgeInsets.all(AppSizes.spaceMd),
      child: Row(
        children: <Widget>[
          ProfileAvatar(
            size: 48,
            photoPath: profile?.photoPath,
          ),
          const SizedBox(width: AppSizes.spaceMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(profile?.name ?? '-', style: AppTextStyles.titleMd),
                if (meta.isNotEmpty)
                  Text(
                    meta,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelSm.copyWith(
                      color: AppColors.inkMuted,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSizes.spaceSm),
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppSizes.radius(AppSizes.radiusChip),
              border: Border.all(
                color: AppColors.ink,
                width: AppSizes.borderThin,
              ),
            ),
            child: SizedBox(
              width: 48,
              height: 48,
              child: IconButton(
                tooltip: 'Hapus data',
                onPressed: onReset,
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.ink,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
