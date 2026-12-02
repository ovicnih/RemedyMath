part of 'remedial_tab_page.dart';

class _RemedialMasthead extends StatelessWidget {
  const _RemedialMasthead({required this.chapter});

  final String chapter;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const EyebrowLabel(
          label: 'REMEDIAL TERSTRUKTUR',
          color: AppColors.accentGreen,
        ),
        const SizedBox(height: AppSizes.spaceSm),
        Text.rich(
          TextSpan(
            text: 'Rute Pemulihan Konsep',
            children: <InlineSpan>[
              TextSpan(
                text: '.',
                style: AppTextStyles.displayLg.copyWith(
                  color: AppColors.accentPink,
                ),
              ),
            ],
          ),
          style: AppTextStyles.displayLg,
        ),
        const SizedBox(height: AppSizes.spaceXs),
        Text(
          chapter,
          style: AppTextStyles.bodyMd.copyWith(color: AppColors.inkMuted),
        ),
      ],
    );
  }
}

class _RemedialSummaryBento extends StatelessWidget {
  const _RemedialSummaryBento({
    required this.passedCount,
    required this.totalNodes,
    required this.passedRatio,
    required this.nextTitle,
    this.onFocusTap,
  });

  final int passedCount;
  final int totalNodes;
  final double passedRatio;
  final String nextTitle;
  final VoidCallback? onFocusTap;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            flex: 5,
            child: NeoCard(
              color: AppColors.surfaceWarm,
              borderWidth: AppSizes.borderThick,
              shadowOffset: AppSizes.shadowOffset,
              padding: const EdgeInsets.all(AppSizes.spaceLg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  const Text('KETUNTASAN', style: AppTextStyles.eyebrow),
                  const SizedBox(height: AppSizes.spaceSm),
                  NeoCountUp(
                    value: passedCount.toDouble(),
                    builder: (_, double v) => Text(
                      '${v.round()}/$totalNodes',
                      style: AppTextStyles.statNumber,
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceSm),
                  NeoProgressBar(
                    value: passedRatio,
                    height: 14,
                    color: AppColors.accentGreen,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSizes.spaceMd),
          Expanded(
            flex: 6,
            child: NeoCard(
              color: AppColors.surface,
              borderWidth: AppSizes.borderThick,
              shadowOffset: AppSizes.shadowOffset,
              padding: const EdgeInsets.all(AppSizes.spaceLg),
              semanticLabel: onFocusTap != null
                  ? 'Buka fokus selanjutnya: $nextTitle'
                  : null,
              onTap: onFocusTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const Expanded(
                        child: Text(
                          'FOKUS SELANJUTNYA',
                          style: AppTextStyles.eyebrow,
                        ),
                      ),
                      if (onFocusTap != null)
                        Container(
                          width: 24,
                          height: 24,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.accentYellow,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.ink,
                              width: AppSizes.borderThin,
                            ),
                          ),
                          child: const Icon(
                            Icons.north_east_rounded,
                            size: 13,
                            color: AppColors.ink,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.spaceSm),
                  Text(
                    nextTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.titleMd,
                  ),
                  const SizedBox(height: AppSizes.spaceXs),
                  Text(
                    'Video + post-test ≥ 60%',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelSm.copyWith(
                      color: AppColors.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NodeTile extends StatelessWidget {
  const _NodeTile({
    required this.info,
    this.step,
    this.showRootBadge = false,
  });

  final NodeProgressInfo info;
  final int? step;
  final bool showRootBadge;

  @override
  Widget build(BuildContext context) {
    final ConceptNode? node = info.node;
    if (node == null) return const SizedBox.shrink();

    final RemedialSession? sess = info.session;
    final double? barValue = info.barValue;
    final bool ok = info.isMasteryOk;
    final bool passed = info.passed;
    final bool studied = info.studied;
    final bool locked = info.locked;
    final List<String> prerequisites = info.prerequisiteTitles;

    final String statusLabel;
    final Color statusBg;
    final IconData statusIcon;
    if (locked) {
      statusLabel = 'Terkunci';
      statusBg = AppColors.surfaceWarm;
      statusIcon = Icons.lock_outline;
    } else if (passed) {
      statusLabel = 'Tuntas';
      statusBg = AppColors.accentGreen;
      statusIcon = Icons.check_circle_outline;
    } else if (sess != null && !sess.passed) {
      statusLabel = 'Belum tuntas';
      statusBg = AppColors.accentPeach;
      statusIcon = Icons.replay_outlined;
    } else if (studied) {
      statusLabel = 'Video selesai · Post-test';
      statusBg = AppColors.accentYellow;
      statusIcon = Icons.quiz_outlined;
    } else {
      statusLabel = 'Siap dipelajari';
      statusBg = AppColors.accentBlue;
      statusIcon = Icons.play_circle_outline;
    }

    final Color badgeBg = locked
        ? AppColors.surfaceWarm
        : (passed ? AppColors.accentGreen : AppColors.accentYellow);

    final Color barFill = locked
        ? AppColors.inkMuted
        : (ok ? AppColors.accentGreen : AppColors.accentPink);

    return NeoCard(
      onTap: () => Flows.openRemedial(context, node.id),
      color: locked ? AppColors.surfaceWarm : AppColors.surface,
      borderWidth: locked ? AppSizes.borderThin : AppSizes.borderThick,
      elevated: !locked,
      semanticLabel: '${node.title}, status $statusLabel',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.spaceSm,
                    vertical: AppSizes.spaceXs,
                  ),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: AppSizes.radius(AppSizes.radiusChip),
                    border: Border.all(
                      color: AppColors.ink,
                      width: AppSizes.borderThin,
                    ),
                  ),
                  child: passed
                      ? const Icon(
                          Icons.check_rounded,
                          size: 18,
                          color: AppColors.ink,
                        )
                      : Text(
                          step != null ? '$step' : 'L${node.level}',
                          style: AppTextStyles.titleSm.copyWith(
                            color: locked ? AppColors.inkMuted : AppColors.ink,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: AppSizes.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(node.title, style: AppTextStyles.titleSm),
                    const SizedBox(height: AppSizes.spaceXs),
                    Wrap(
                      spacing: AppSizes.spaceXs,
                      runSpacing: AppSizes.spaceXs,
                      children: <Widget>[
                        Pill(
                          label: statusLabel,
                          icon: statusIcon,
                          background: statusBg,
                          bordered: true,
                        ),
                        if (showRootBadge)
                          const Pill(
                            label: 'Akar masalah',
                            background: AppColors.accentPink,
                            bordered: true,
                          ),
                      ],
                    ),
                    if (prerequisites.isNotEmpty) ...<Widget>[
                      const SizedBox(height: AppSizes.spaceXs),
                      Text(
                        'Prasyarat: ${prerequisites.join(', ')}',
                        style: AppTextStyles.labelSm.copyWith(
                          color: AppColors.inkMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSizes.spaceXs),
              const Icon(Icons.chevron_right_rounded, color: AppColors.ink),
            ],
          ),
          if (barValue != null) ...<Widget>[
            const SizedBox(height: AppSizes.spaceMd),
            Row(
              children: <Widget>[
                Expanded(
                  child: NeoProgressBar(
                    value: barValue,
                    height: 14,
                    color: barFill,
                  ),
                ),
                const SizedBox(width: AppSizes.spaceMd),
                Text(
                  sess != null ? '${sess.score}%' : Formatters.percent(barValue),
                  style: AppTextStyles.labelStrong,
                ),
              ],
            ),
          ] else ...<Widget>[
            const SizedBox(height: AppSizes.spaceSm),
            Text(
              'Belum dinilai • ${node.keyPoints.length} poin kunci',
              style: AppTextStyles.labelSm.copyWith(color: AppColors.inkMuted),
            ),
          ],
        ],
      ),
    );
  }
}
