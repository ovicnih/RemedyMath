part of 'diagnosis_result_page.dart';

/// Kartu akar masalah, callout konsep prasyarat, dan perbandingan pola.
class _RootCauseCard extends StatelessWidget {
  const _RootCauseCard({required this.controller, required this.root});

  final AppController controller;
  final ConceptNode root;

  @override
  Widget build(BuildContext context) {
    final List<ConceptNode> chain = controller.graph.chainTo(root.id);
    return NeoCard(
      color: AppColors.surface,
      padding: const EdgeInsets.all(AppSizes.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SectionTitle(
            'Akar masalah terdeteksi',
            icon: Icons.troubleshoot,
            iconBackground: AppColors.accentPink,
            style: AppTextStyles.titleMd,
          ),
          const SizedBox(height: AppSizes.spaceMd),
          Container(
            padding: const EdgeInsets.all(AppSizes.spaceLg),
            decoration: BoxDecoration(
              color: AppColors.accentYellow,
              borderRadius: AppSizes.radius(AppSizes.radiusChip),
              border: Border.all(
                color: AppColors.ink,
                width: AppSizes.borderThick,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text('KONSEP SPESIFIK', style: AppTextStyles.eyebrow),
                const SizedBox(height: AppSizes.spaceXs),
                Text(root.title, style: AppTextStyles.titleMd),
                if (chain.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSizes.spaceMd),
                  Wrap(
                    spacing: AppSizes.spaceXs,
                    runSpacing: AppSizes.spaceXs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      for (int i = 0; i < chain.length; i++)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            if (i > 0) ...<Widget>[
                              const ExcludeSemantics(
                                child: Icon(
                                  Icons.chevron_right_rounded,
                                  size: 16,
                                  color: AppColors.ink,
                                ),
                              ),
                              const SizedBox(width: AppSizes.spaceXs),
                            ],
                            Pill(
                              label: chain[i].shortTitle,
                              background: AppColors.surface,
                              bordered: true,
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSizes.spaceLg),
          const Text('Analisis cara berpikirmu', style: AppTextStyles.titleSm),
          const SizedBox(height: AppSizes.spaceXs),
          Text(
            root.misconception,
            style: AppTextStyles.bodyMd.copyWith(color: AppColors.inkMuted),
          ),
          const SizedBox(height: AppSizes.spaceMd),
          LayoutBuilder(
            builder: (BuildContext ctx, BoxConstraints constraints) {
              final bool stack = constraints.maxWidth < 360 ||
                  MediaQuery.textScalerOf(ctx).scale(1.0) >= 1.25;
              final Widget wrongPanel =
                  _PatternPanel(correct: false, text: root.wrongPattern);
              final Widget rightPanel =
                  _PatternPanel(correct: true, text: root.correctPattern);
              if (stack) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    wrongPanel,
                    const SizedBox(height: AppSizes.spaceMd),
                    rightPanel,
                  ],
                );
              }
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Expanded(child: wrongPanel),
                    const SizedBox(width: AppSizes.spaceMd),
                    Expanded(child: rightPanel),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Panel pola keliru (surfaceWarm + aksen pink) vs solusi tepat (surface + mint).
class _PatternPanel extends StatelessWidget {
  const _PatternPanel({required this.correct, required this.text});

  final bool correct;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.spaceMd),
      decoration: BoxDecoration(
        color: correct ? AppColors.surface : AppColors.surfaceWarm,
        borderRadius: AppSizes.radius(AppSizes.radiusChip),
        border: Border.all(color: AppColors.ink, width: AppSizes.borderThin),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Pill(
            label: correct ? 'Solusi tepat' : 'Pola keliru',
            icon: correct ? Icons.check_rounded : Icons.close_rounded,
            background: correct ? AppColors.accentGreen : AppColors.accentPink,
            bordered: true,
          ),
          const SizedBox(height: AppSizes.spaceSm),
          Text(
            text,
            style: AppTextStyles.mathInline.copyWith(
              decoration: correct ? null : TextDecoration.lineThrough,
            ),
          ),
        ],
      ),
    );
  }
}

/// Rute Belajar Lengkap dengan progress mastery dan navigasi ke materi.
class _RouteCard extends StatelessWidget {
  const _RouteCard({
    required this.controller,
    required this.result,
    required this.root,
  });

  final AppController controller;
  final DiagnosticResult result;
  final ConceptNode root;

  @override
  Widget build(BuildContext context) {
    return NeoCard(
      color: AppColors.surface,
      padding: const EdgeInsets.all(AppSizes.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle(
            'Rute belajar lengkap',
            icon: Icons.route_rounded,
            iconBackground: AppColors.accentYellow,
            style: AppTextStyles.titleMd,
          ),
          const SizedBox(height: AppSizes.spaceMd),
          for (int i = 0; i < result.learningPath.length; i++)
            _RouteItem(
              controller: controller,
              nodeId: result.learningPath[i],
              step: i + 1,
              isRoot: result.learningPath[i] == root.id,
              isLast: i == result.learningPath.length - 1,
            ),
        ],
      ),
    );
  }
}

class _RouteItem extends StatelessWidget {
  const _RouteItem({
    required this.controller,
    required this.nodeId,
    required this.step,
    required this.isRoot,
    required this.isLast,
  });

  final AppController controller;
  final String nodeId;
  final int step;
  final bool isRoot;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final NodeProgressInfo info = controller.nodeProgress(nodeId);
    final RemedialSession? session = info.session;
    final bool studied = info.studied;
    final bool finished = info.finished;
    final bool locked = info.locked;
    final double? barValue = info.barValue;

    final String masteryLine;
    if (session != null) {
      masteryLine = 'Post-test: ${session.score}% · '
          '${session.passed ? 'lulus' : 'belum lulus'}';
    } else if (barValue != null) {
      masteryLine = 'Penguasaan awal: ${Formatters.percent(barValue)}';
    } else {
      masteryLine = 'Belum dinilai';
    }

    final String statusLabel;
    final Color statusBg;
    final IconData statusIcon;
    if (locked) {
      statusLabel = 'Terkunci';
      statusBg = AppColors.surfaceWarm;
      statusIcon = Icons.lock_outline;
    } else if (finished) {
      statusLabel = 'Tuntas';
      statusBg = AppColors.accentGreen;
      statusIcon = Icons.check_circle_outline;
    } else if (session != null && !session.passed) {
      statusLabel = 'Belum tuntas';
      statusBg = AppColors.accentPeach;
      statusIcon = Icons.replay_outlined;
    } else if (studied) {
      statusLabel = 'Video selesai · Post-test';
      statusBg = AppColors.accentYellow;
      statusIcon = Icons.quiz_outlined;
    } else {
      statusLabel = 'Belum dimulai';
      statusBg = AppColors.accentBlue;
      statusIcon = Icons.play_circle_outline;
    }

    final Color stepBg = locked
        ? AppColors.surfaceWarm
        : (finished ? AppColors.accentGreen : AppColors.accentYellow);

    final Color barColor = locked
        ? AppColors.inkMuted
        : (info.isMasteryOk ? AppColors.accentGreen : AppColors.accentPink);

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : AppSizes.spaceMd),
      child: NeoCard(
        color: locked ? AppColors.surfaceWarm : AppColors.surface,
        borderWidth: locked ? AppSizes.borderThin : AppSizes.borderThick,
        elevated: !locked,
        padding: const EdgeInsets.all(AppSizes.spaceMd),
        semanticLabel: '${info.title}, $statusLabel',
        onTap: () => Flows.openRemedial(context, nodeId),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.spaceSm,
                      vertical: AppSizes.spaceXs,
                    ),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: stepBg,
                      borderRadius: AppSizes.radius(AppSizes.radiusChip),
                      border: Border.all(
                        color: AppColors.ink,
                        width: AppSizes.borderThin,
                      ),
                    ),
                    child: finished
                        ? const Icon(
                            Icons.check_rounded,
                            size: 17,
                            color: AppColors.ink,
                          )
                        : Text(
                            '$step',
                            style: AppTextStyles.titleSm.copyWith(
                              color:
                                  locked ? AppColors.inkMuted : AppColors.ink,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: AppSizes.spaceMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        info.title,
                        style: AppTextStyles.titleSm,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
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
                          if (isRoot)
                            const Pill(
                              label: 'Akar masalah',
                              background: AppColors.accentPink,
                              bordered: true,
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSizes.spaceXs),
                      Text(
                        masteryLine,
                        style: AppTextStyles.labelSm.copyWith(
                          color: AppColors.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSizes.spaceXs),
                const ExcludeSemantics(
                  child: Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
            if (barValue != null) ...<Widget>[
              const SizedBox(height: AppSizes.spaceMd),
              NeoProgressBar(
                value: barValue,
                height: 12,
                color: barColor,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EncourageCard extends StatelessWidget {
  const _EncourageCard();

  @override
  Widget build(BuildContext context) {
    return NeoCard(
      color: AppColors.surfaceWarm,
      borderWidth: AppSizes.borderThin,
      shadowOffset: AppSizes.shadowSmallOffset,
      padding: const EdgeInsets.all(AppSizes.spaceLg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ExcludeSemantics(
            child: Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.accentBlue,
                borderRadius: AppSizes.radius(AppSizes.radiusChip),
                border: Border.all(
                  color: AppColors.ink,
                  width: AppSizes.borderThin,
                ),
              ),
              child: const Icon(
                Icons.psychology_alt_outlined,
                size: 18,
                color: AppColors.ink,
              ),
            ),
          ),
          const SizedBox(width: AppSizes.spaceMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text('Normal & wajar!', style: AppTextStyles.titleSm),
                const SizedBox(height: AppSizes.spaceXs),
                Text(
                  'Banyak siswa kelas 10 mengalami kendala serupa di awal '
                  'semester. Pelajari rumus inti dan poin kuncinya, lalu uji '
                  'dengan post-test.',
                  style: AppTextStyles.bodyMd.copyWith(
                    color: AppColors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
