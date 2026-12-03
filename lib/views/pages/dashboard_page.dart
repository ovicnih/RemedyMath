import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/app_controller.dart';
import '../../core/app_colors.dart';
import '../../core/app_sizes.dart';
import '../../core/app_text_styles.dart';
import '../../core/formatters.dart';
import '../../core/neo_page_route.dart';
import '../../models/models.dart';
import '../flows.dart';
import '../widgets/common.dart';
import 'diagnosis_result_page.dart';

part 'dashboard_sections.dart';
part 'dashboard_bento_cards.dart';

/// Beranda siswa (Pilot v3) — 60-30-10 Staggered Bento × Neo-Brutalism Mobile.
///
/// Seluruh kontrak state, aksi, dan navigasi tetap mengikuti `docs/screen_contracts.md`.
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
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
    final ConceptNode? root = c.rootCause;
    final ConceptNode? nextNode = c.nextRemedialNode;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: <Widget>[
          AppHeader(showBorder: _scrolled),
          Expanded(
            child: SafeArea(
              top: false,
              bottom: false,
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
                        NeoEntryStaggerItem(
                          index: 0,
                          child: _EditorialGreeting(
                            name: c.profile?.firstName ?? 'Siswa',
                            hasResult: r != null,
                            hasRemedial: r != null && nextNode != null,
                          ),
                        ),
                        const SizedBox(height: AppSizes.spaceLg),
                        if (r == null) ...<Widget>[
                          NeoEntryStaggerItem(
                            index: 1,
                            child: _EmptyHeroCard(
                              questionCount:
                                  c.content.diagnosticQuestions.length,
                              durationMinutes: c.content.durationMinutes,
                              onStartDiagnostic: () =>
                                  Flows.startDiagnostic(context),
                            ),
                          ),
                          const SizedBox(height: AppSizes.spaceMd),
                          NeoEntryStaggerItem(
                            index: 2,
                            child: _EmptySummaryRow(
                              passedCount: c.passedCount,
                              totalNodes: c.totalNodes,
                              passedRatio: c.passedRatio,
                              onOpenRemedialTab: () => c.setTab(2),
                              onOpenDiagnosticTab: () => c.setTab(1),
                            ),
                          ),
                        ] else ...<Widget>[
                          NeoEntryStaggerItem(
                            index: 1,
                            child: _StaggeredBentoCluster(
                              controller: c,
                              result: r,
                              root: root,
                              nextNode: nextNode,
                            ),
                          ),
                          const SizedBox(height: AppSizes.spaceMd),
                          NeoEntryStaggerItem(
                            index: 2,
                            child: NeoButton(
                              expand: true,
                              compact: true,
                              color: AppColors.surface,
                              shadowOffset: AppSizes.shadowSmallOffset,
                              icon: Icons.refresh_rounded,
                              label: 'Ulangi Tes Diagnostik',
                              onPressed: () => Flows.startDiagnostic(context),
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSizes.spaceXl),
                        NeoEntryStaggerItem(
                          index: 3,
                          child: _HorizontalRouteStrip(
                            controller: c,
                            result: r,
                          ),
                        ),
                        const SizedBox(height: AppSizes.spaceXl),
                        NeoEntryStaggerItem(
                          index: 3,
                          child: _HistorySection(controller: c),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
