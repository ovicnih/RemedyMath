part of 'dashboard_page.dart';

/// Header editorial ringkas dengan tipografi Display dan aksen tanda baca.
class _EditorialGreeting extends StatelessWidget {
  const _EditorialGreeting({
    required this.name,
    required this.hasResult,
    required this.hasRemedial,
  });

  final String name;
  final bool hasResult;
  final bool hasRemedial;

  @override
  Widget build(BuildContext context) {
    final String headline = hasRemedial
        ? 'Ayo tuntaskan'
        : (hasResult ? 'Konsep mantap' : 'Siap belajar');
    final String punctuation = hasResult && !hasRemedial ? '.' : '!';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Halo, $name',
          style: AppTextStyles.labelMd.copyWith(color: AppColors.inkMuted),
        ),
        const SizedBox(height: 2),
        Text.rich(
          TextSpan(
            children: <InlineSpan>[
              TextSpan(text: headline),
              TextSpan(
                text: punctuation,
                style:
                    AppTextStyles.displayLg.copyWith(color: AppColors.accentPink),
              ),
            ],
          ),
          style: AppTextStyles.displayLg,
        ),
      ],
    );
  }
}

/// Hero tunggal untuk pengguna baru (bebas redundansi & placeholder kosong).
class _EmptyHeroCard extends StatelessWidget {
  const _EmptyHeroCard({
    required this.questionCount,
    required this.durationMinutes,
    required this.onStartDiagnostic,
  });

  final int questionCount;
  final int durationMinutes;
  final VoidCallback onStartDiagnostic;

  @override
  Widget build(BuildContext context) {
    return NeoCard(
      color: AppColors.accentYellow,
      shadowOffset: AppSizes.shadowArt,
      padding: const EdgeInsets.all(AppSizes.spaceXl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSizes.spaceSm,
            runSpacing: AppSizes.spaceSm,
            children: <Widget>[
              const EyebrowLabel(
                label: 'Mulai Di Sini',
                color: AppColors.surface,
                tilted: true,
              ),
              Pill(
                label: '$questionCount soal · $durationMinutes mnt',
                background: AppColors.surface,
                bordered: true,
              ),
            ],
          ),
          const SizedBox(height: AppSizes.spaceLg),
          const Text(
            'Temukan akar kesulitan matematikamu',
            style: AppTextStyles.titleLg,
          ),
          const SizedBox(height: AppSizes.spaceSm),
          const Text(
            'Tes singkat adaptif IRT untuk memetakan penguasaan prasyarat aljabar.',
            style: AppTextStyles.bodyMd,
          ),
          const SizedBox(height: AppSizes.spaceLg),
          NeoButton(
            expand: true,
            color: AppColors.ink,
            foregroundColor: AppColors.surface,
            icon: Icons.play_arrow_rounded,
            label: 'Mulai Tes Diagnostik',
            onPressed: onStartDiagnostic,
          ),
        ],
      ),
    );
  }
}

/// Baris ringkas 2 kartu putih bersih untuk status awal (tanpa nilai kosong).
class _EmptySummaryRow extends StatelessWidget {
  const _EmptySummaryRow({
    required this.passedCount,
    required this.totalNodes,
    required this.passedRatio,
    required this.onOpenRemedialTab,
    required this.onOpenDiagnosticTab,
  });

  final int passedCount;
  final int totalNodes;
  final double passedRatio;
  final VoidCallback onOpenRemedialTab;
  final VoidCallback onOpenDiagnosticTab;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            child: _MasteryBentoCard(
              passedCount: passedCount,
              totalNodes: totalNodes,
              passedRatio: passedRatio,
              onTap: onOpenRemedialTab,
            ),
          ),
          const SizedBox(width: AppSizes.spaceMd),
          Expanded(
            child: NeoCard(
              color: AppColors.surface,
              padding: const EdgeInsets.all(AppSizes.spaceMd),
              semanticLabel: 'Peta materi, $totalNodes sub-konsep',
              onTap: onOpenDiagnosticTab,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Row(
                    children: <Widget>[
                      Expanded(
                        child: Text('PETA MATERI', style: AppTextStyles.eyebrow),
                      ),
                      _IconStamp(
                        icon: Icons.hub_outlined,
                        color: AppColors.accentViolet,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.spaceMd),
                  Text(
                    '$totalNodes sub-konsep',
                    style: AppTextStyles.titleLg,
                  ),
                  const SizedBox(height: AppSizes.spaceSm),
                  Text(
                    'Siap dipetakan',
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

/// Masonry asimetris 2 kolom sejajar berbasis minHeight (aman Dynamic Type).
class _StaggeredBentoCluster extends StatelessWidget {
  const _StaggeredBentoCluster({
    required this.controller,
    required this.result,
    required this.root,
    required this.nextNode,
  });

  final AppController controller;
  final DiagnosticResult result;
  final ConceptNode? root;
  final ConceptNode? nextNode;

  @override
  Widget build(BuildContext context) {
    final List<double> barValues = controller.orderedSubConceptBarValues;
    final NodeProgressInfo? nextInfo =
        nextNode == null ? null : controller.nodeProgress(nextNode!.id);
    final bool isRootNext =
        root != null && nextNode != null && root!.id == nextNode!.id;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            children: <Widget>[
              _FocusActionBentoCard(
                nextNode: nextNode,
                nextInfo: nextInfo,
                isRootCause: isRootNext,
                questionCount: controller.content.diagnosticQuestions.length,
                durationMinutes: controller.content.durationMinutes,
                onTap: nextNode != null
                    ? () => Flows.openRemedial(context, nextNode!.id)
                    : () => Flows.startDiagnostic(context),
              ),
              const SizedBox(height: AppSizes.spaceMd),
              _ThetaEqualizerBentoCard(
                theta: result.theta,
                proficiencyLabel: controller.irt.proficiencyLabel(result.theta),
                barValues: barValues,
                masteredCount: controller.masteredCount,
                totalNodes: controller.totalNodes,
                onTap: () => controller.setTab(3),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSizes.spaceMd),
        Expanded(
          child: Column(
            children: <Widget>[
              _ScoreRingBentoCard(
                result: result,
                onTap: () => Navigator.of(context).push(
                  NeoPageRoute<void>(
                    builder: (_) => const DiagnosisResultPage(),
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.spaceMd),
              _MasteryBentoCard(
                passedCount: controller.passedCount,
                totalNodes: controller.totalNodes,
                passedRatio: controller.passedRatio,
                onTap: () => controller.setTab(2),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Carousel kartu langkah belajar horizontal (0° sejajar, lebar & tinggi adaptif).
class _HorizontalRouteStrip extends StatelessWidget {
  const _HorizontalRouteStrip({
    required this.controller,
    required this.result,
  });

  final AppController controller;
  final DiagnosticResult? result;

  @override
  Widget build(BuildContext context) {
    final List<ConceptNode> nodes = controller.dashboardRouteNodes;
    final bool hasPath = (result?.learningPath ?? const <String>[]).isNotEmpty;
    final String heading = hasPath ? 'Rute Belajarmu' : 'Peta Konsep Materi';
    final String? nextId = controller.nextRemedialNode?.id;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SectionTitle(
          heading,
          icon: Icons.route_rounded,
          iconBackground: AppColors.accentBlue,
          trailing: TextButton(
            onPressed: () => controller.setTab(2),
            child: const Text('Lihat semua'),
          ),
        ),
        const SizedBox(height: AppSizes.spaceMd),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (int i = 0; i < nodes.length; i++) ...<Widget>[
                _RouteMiniCard(
                  info: controller.nodeProgress(nodes[i].id),
                  step: i + 1,
                  isActiveNext: nextId == nodes[i].id,
                  onTap: () => Flows.openRemedial(context, nodes[i].id),
                ),
                if (i < nodes.length - 1) const SizedBox(width: AppSizes.spaceMd),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Riwayat sesi remedial terbaru (maksimal 3 entri di Beranda).
class _HistorySection extends StatelessWidget {
  const _HistorySection({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final List<RemedialSession> recent = controller.recentSessions(3);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SectionTitle(
          'Riwayat Belajar',
          icon: Icons.history_rounded,
          iconBackground: AppColors.accentViolet,
          trailing: recent.isNotEmpty
              ? TextButton(
                  onPressed: () => controller.setTab(3),
                  child: const Text('Semua'),
                )
              : null,
        ),
        const SizedBox(height: AppSizes.spaceMd),
        if (recent.isEmpty)
          const EmptyState(
            icon: Icons.history_edu_outlined,
            title: 'Belum ada riwayat sesi',
            message:
                'Sesi post-test remedial yang kamu selesaikan akan tampil di sini.',
          )
        else
          for (final RemedialSession s in recent)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSizes.spaceMd),
              child: SessionTile(
                title: s.title,
                dateLabel: Formatters.shortDate(s.date),
                subtitle: s.label,
                score: s.score,
                passed: s.passed,
                onAction: () => Flows.openRemedial(context, s.nodeId),
              ),
            ),
      ],
    );
  }
}
