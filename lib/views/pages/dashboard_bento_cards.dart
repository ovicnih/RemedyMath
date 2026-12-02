part of 'dashboard_page.dart';

/// Kiri-Atas (Pendek, Kuning Pop): Kartu Aksi Fokus satu-satunya di atas lipatan.
class _FocusActionBentoCard extends StatelessWidget {
  const _FocusActionBentoCard({
    required this.nextNode,
    required this.nextInfo,
    required this.isRootCause,
    required this.questionCount,
    required this.durationMinutes,
    required this.onTap,
  });

  final ConceptNode? nextNode;
  final NodeProgressInfo? nextInfo;
  final bool isRootCause;
  final int questionCount;
  final int durationMinutes;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool hasRemedial = nextNode != null;
    final String title = hasRemedial ? nextNode!.shortTitle : 'Semua Tuntas';
    final String status = hasRemedial
        ? ((nextInfo != null && nextInfo!.studied && !nextInfo!.passed)
            ? 'Siap post-test'
            : '${nextNode!.keyPoints.length} poin kunci')
        : '$questionCount soal · $durationMinutes mnt';

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 156),
      child: NeoCard(
        color: AppColors.accentYellow,
        padding: const EdgeInsets.all(AppSizes.spaceMd),
        semanticLabel: hasRemedial
            ? '${isRootCause ? 'Akar masalah, ' : 'Lanjutkan '}$title, $status'
            : 'Semua konsep tuntas, ketuk untuk evaluasi ulang',
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: isRootCause
                        ? const Pill(
                            label: 'Akar masalah',
                            background: AppColors.accentPink,
                            bordered: true,
                          )
                        : Text(
                            hasRemedial ? 'LANJUTKAN' : 'EVALUASI',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.eyebrow,
                          ),
                  ),
                ),
                const SizedBox(width: AppSizes.spaceXs),
                const ExcludeSemantics(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.ink,
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: Icon(
                        Icons.north_east_rounded,
                        size: 14,
                        color: AppColors.surface,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.spaceMd),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMd,
                ),
                const SizedBox(height: AppSizes.spaceXs),
                Text(
                  status,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelSm,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Kiri-Bawah (Tinggi, Putih Bersih — Anchor 60-30-10): Skor IRT + Mini Bar Chart.
class _ThetaEqualizerBentoCard extends StatelessWidget {
  const _ThetaEqualizerBentoCard({
    required this.theta,
    required this.proficiencyLabel,
    required this.barValues,
    required this.masteredCount,
    required this.totalNodes,
    required this.onTap,
  });

  final double theta;
  final String proficiencyLabel;
  final List<double> barValues;
  final int masteredCount;
  final int totalNodes;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 204),
      child: NeoCard(
        color: AppColors.surface,
        padding: const EdgeInsets.all(AppSizes.spaceMd),
        semanticLabel:
            'Skor IRT ${Formatters.theta(theta)}, tingkat $proficiencyLabel, $masteredCount dari $totalNodes sub-konsep tuntas',
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'SKOR IRT (θ)',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.eyebrow,
                  ),
                ),
                ExcludeSemantics(
                  child: Icon(
                    Icons.equalizer_rounded,
                    size: 16,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.spaceSm),
            Wrap(
              spacing: AppSizes.spaceSm,
              runSpacing: AppSizes.spaceXs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                NeoCountUp(
                  value: theta,
                  builder: (_, double v) => Text(
                    Formatters.theta(v),
                    style: AppTextStyles.statNumber,
                  ),
                ),
                Pill(
                  label: proficiencyLabel,
                  background: AppColors.accentBlue,
                  bordered: true,
                ),
              ],
            ),
            const SizedBox(height: AppSizes.spaceMd),
            NeoMiniBarChart(values: barValues, height: 52),
            const SizedBox(height: AppSizes.spaceSm),
            Text(
              '$masteredCount/$totalNodes sub-konsep ≥ 60%',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(color: AppColors.inkMuted),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kanan-Atas (Tinggi, Soft Violet): Skor Diagnostik dengan Ring Gauge 270°.
class _ScoreRingBentoCard extends StatelessWidget {
  const _ScoreRingBentoCard({
    required this.result,
    required this.onTap,
  });

  final DiagnosticResult result;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final int score = Formatters.score(result.accuracy);

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 204),
      child: NeoCard(
        color: AppColors.accentViolet,
        padding: const EdgeInsets.all(AppSizes.spaceMd),
        semanticLabel:
            'Skor diagnostik $score dari 100 pada ${Formatters.shortDate(result.date)}',
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            const Row(
              children: <Widget>[
                Expanded(
                  child: Text('DIAGNOSTIK', style: AppTextStyles.eyebrow),
                ),
                ExcludeSemantics(
                  child: Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.spaceSm),
            Center(
              child: NeoCountUp(
                value: score.toDouble(),
                builder: (_, double v) => NeoArcGauge(
                  fraction: result.accuracy,
                  centerValue: '${v.round()}',
                  centerSuffix: '/100',
                  size: 96,
                ),
              ),
            ),
            const SizedBox(height: AppSizes.spaceSm),
            Text(
              'Tes · ${Formatters.shortDate(result.date)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelSm,
            ),
          ],
        ),
      ),
    );
  }
}

/// Kanan-Bawah (Pendek, Putih Bersih, Lurus 0°): Ketuntasan dengan stamp mint.
class _MasteryBentoCard extends StatelessWidget {
  const _MasteryBentoCard({
    required this.passedCount,
    required this.totalNodes,
    required this.passedRatio,
    required this.onTap,
  });

  final int passedCount;
  final int totalNodes;
  final double passedRatio;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 156),
      child: NeoCard(
        color: AppColors.surface,
        padding: const EdgeInsets.all(AppSizes.spaceMd),
        semanticLabel: 'Ketuntasan materi, $passedCount dari $totalNodes materi',
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            const Row(
              children: <Widget>[
                Expanded(
                  child: Text('TUNTAS', style: AppTextStyles.eyebrow),
                ),
                _IconStamp(
                  icon: Icons.verified_outlined,
                  color: AppColors.accentGreen,
                ),
              ],
            ),
            const SizedBox(height: AppSizes.spaceMd),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                NeoCountUp(
                  value: passedCount.toDouble(),
                  builder: (_, double v) => Text(
                    '${v.round()}/$totalNodes materi',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.titleLg,
                  ),
                ),
                const SizedBox(height: AppSizes.spaceSm),
                NeoProgressBar(
                  value: passedRatio,
                  height: 12,
                  color: AppColors.accentGreen,
                  trackColor: AppColors.surfaceWarm,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _IconStamp extends StatelessWidget {
  const _IconStamp({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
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
    );
  }
}

/// Kartu langkah untuk Carousel Rute Belajar (0° lurus, minHeight aman Dynamic Type).
class _RouteMiniCard extends StatelessWidget {
  const _RouteMiniCard({
    required this.info,
    required this.step,
    required this.isActiveNext,
    required this.onTap,
  });

  final NodeProgressInfo info;
  final int step;
  final bool isActiveNext;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color cardColor = info.passed
        ? AppColors.accentGreen
        : (info.locked ? AppColors.surfaceWarm : AppColors.surface);
    final String status = info.locked
        ? 'Terkunci'
        : (info.passed
            ? 'Tuntas'
            : (info.studied ? 'Siap post-test' : 'Siap dipelajari'));
    final String stepCode = step.toString().padLeft(2, '0');
    final String title = info.node?.shortTitle ?? info.title;

    return ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: 152,
        maxWidth: 172,
        minHeight: 120,
      ),
      child: NeoCard(
        color: cardColor,
        borderWidth: info.locked ? AppSizes.borderThin : AppSizes.borderThick,
        elevated: !info.locked,
        shadowOffset: AppSizes.shadowSmallOffset,
        padding: const EdgeInsets.all(AppSizes.spaceMd),
        semanticLabel: 'Langkah $stepCode, $title, status $status',
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'LANGKAH $stepCode',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption,
                  ),
                ),
                if (isActiveNext && !info.passed)
                  const Pill(
                    label: 'Aktif',
                    background: AppColors.accentYellow,
                    bordered: true,
                  )
                else
                  ExcludeSemantics(
                    child: Icon(
                      info.locked
                          ? Icons.lock_outline
                          : (info.passed
                              ? Icons.check_circle_outline
                              : Icons.play_circle_outline),
                      size: 16,
                      color: AppColors.ink,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSizes.spaceSm),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.titleSm,
            ),
            const SizedBox(height: AppSizes.spaceSm),
            Text(
              status,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(
                color: info.locked ? AppColors.inkMuted : AppColors.ink,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
