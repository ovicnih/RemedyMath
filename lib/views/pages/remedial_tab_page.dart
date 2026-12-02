import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/app_controller.dart';
import '../../core/app_colors.dart';
import '../../core/app_sizes.dart';
import '../../core/app_text_styles.dart';
import '../../core/formatters.dart';
import '../../models/models.dart';
import '../flows.dart';
import '../widgets/common.dart';

part 'remedial_tab_sections.dart';

/// Tab Remedial: rute belajar personal dan peta materi prasyarat.
class RemedialTabPage extends StatefulWidget {
  const RemedialTabPage({super.key});

  @override
  State<RemedialTabPage> createState() => _RemedialTabPageState();
}

class _RemedialTabPageState extends State<RemedialTabPage> {
  bool _scrolled = false;

  bool _onScroll(ScrollNotification notification) {
    final bool next = notification.metrics.pixels > 4;
    if (next != _scrolled) {
      setState(() => _scrolled = next);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final AppController c = context.watch<AppController>();
    final DiagnosticResult? r = c.latestResult;
    final List<String> path = r?.learningPath ?? <String>[];
    final ConceptNode? nextNode = c.nextRemedialNode;
    final List<ConceptNode> orderedNodes = c.graph.ordered;
    final int routeEndIndex = (r == null || path.isEmpty) ? 4 : 3 + path.length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: remediAppBar(context, 'Remedial', showBorder: _scrolled),
      body: SafeArea(
        child: NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.spaceLg,
                  AppSizes.spaceSm,
                  AppSizes.spaceLg,
                  AppSizes.space2xl,
                ),
                children: <Widget>[
                  NeoReveal(
                    index: 0,
                    child: _RemedialMasthead(chapter: c.content.chapter),
                  ),
                  const SizedBox(height: AppSizes.spaceMd),
                  NeoReveal(
                    index: 1,
                    child: _RemedialSummaryBento(
                      passedCount: c.passedCount,
                      totalNodes: c.totalNodes,
                      passedRatio: c.passedRatio,
                      nextTitle: r == null
                          ? 'Menunggu tes'
                          : (nextNode?.shortTitle ?? 'Semua tuntas'),
                      onFocusTap: (r != null && nextNode != null)
                          ? () => Flows.openRemedial(context, nextNode.id)
                          : null,
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceLg),
                  const NeoReveal(
                    index: 2,
                    child: SectionTitle(
                      'Rute Belajar Personal',
                      icon: Icons.route_rounded,
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceMd),
                  if (r == null)
                    NeoReveal(
                      index: 3,
                      child: EmptyState(
                        icon: Icons.assignment_outlined,
                        title: 'Belum ada rute belajar',
                        message:
                            'Kerjakan tes diagnostik agar RemedyMath dapat '
                            'menyusun rute remedialmu.',
                        action: NeoButton(
                          expand: true,
                          color: AppColors.accentYellow,
                          icon: Icons.play_arrow_rounded,
                          label: 'Mulai Tes Diagnostik',
                          onPressed: () => Flows.startDiagnostic(context),
                        ),
                      ),
                    )
                  else if (path.isEmpty)
                    const NeoReveal(
                      index: 3,
                      child: EmptyState(
                        icon: Icons.emoji_events_outlined,
                        title: 'Semua konsep tuntas!',
                        message:
                            'Tidak ada materi yang perlu diremedial saat ini.',
                      ),
                    )
                  else
                    for (int i = 0; i < path.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSizes.spaceMd),
                        child: NeoReveal(
                          index: 3 + i,
                          child: _NodeTile(
                            info: c.nodeProgress(path[i]),
                            step: i + 1,
                            showRootBadge: path[i] == r.rootCauseId,
                          ),
                        ),
                      ),
                  const SizedBox(height: AppSizes.spaceLg),
                  NeoReveal(
                    index: routeEndIndex,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const SectionTitle(
                          'Peta Materi (Knowledge Graph)',
                          icon: Icons.hub_outlined,
                        ),
                        const SizedBox(height: AppSizes.spaceXs),
                        Text(
                          'Urutan prasyarat dari konsep dasar hingga lanjut.',
                          style: AppTextStyles.labelMd.copyWith(
                            color: AppColors.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceMd),
                  if (orderedNodes.isEmpty)
                    const EmptyState(
                      icon: Icons.hub_outlined,
                      title: 'Peta materi kosong',
                      message:
                          'Belum ada modul konsep yang tersedia pada topik ini.',
                    )
                  else
                    for (int i = 0; i < orderedNodes.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSizes.spaceMd),
                        child: NeoReveal(
                          index: routeEndIndex + 1 + i,
                          child: _NodeTile(
                            info: c.nodeProgress(
                              orderedNodes[i].id,
                              includePrerequisites: true,
                            ),
                          ),
                        ),
                      ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
