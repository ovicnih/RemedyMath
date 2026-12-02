import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/app_controller.dart';
import '../../core/app_colors.dart';
import '../../core/app_constants.dart';
import '../../core/app_sizes.dart';
import '../../core/app_text_styles.dart';
import '../../core/formatters.dart';
import '../../models/models.dart';
import '../flows.dart';
import '../widgets/common.dart';

part 'progress_sections.dart';

/// Tab Progres: perkembangan θ, penguasaan materi, riwayat sesi, dan profil.
class ProgressPage extends StatefulWidget {
  const ProgressPage({super.key});

  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends State<ProgressPage> {
  bool _scrolled = false;

  bool _onScroll(ScrollNotification notification) {
    final bool next = notification.metrics.pixels > 4;
    if (next != _scrolled) {
      setState(() => _scrolled = next);
    }
    return false;
  }

  Future<void> _reset(BuildContext context) async {
    final AppController c = context.read<AppController>();
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('Hapus semua data?'),
        content: const Text(
          'Profil, hasil diagnostik, dan riwayat akan dihapus dari perangkat.',
        ),
        actionsPadding: const EdgeInsets.fromLTRB(
          AppSizes.spaceLg,
          0,
          AppSizes.spaceLg,
          AppSizes.spaceLg,
        ),
        actions: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: NeoButton(
                  expand: true,
                  compact: true,
                  color: AppColors.surface,
                  shadowOffset: AppSizes.shadowSmallOffset,
                  label: 'Batal',
                  onPressed: () => Navigator.pop(ctx, false),
                ),
              ),
              const SizedBox(width: AppSizes.spaceSm),
              Expanded(
                child: NeoButton(
                  expand: true,
                  compact: true,
                  color: AppColors.accentPink,
                  shadowOffset: AppSizes.shadowSmallOffset,
                  label: 'Hapus',
                  onPressed: () => Navigator.pop(ctx, true),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    if (ok == true) await c.resetAll();
  }

  @override
  Widget build(BuildContext context) {
    final AppController c = context.watch<AppController>();
    final DiagnosticResult? r = c.latestResult;
    final List<ThetaPoint> hist = c.recentHistory(8);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: remediAppBar(context, 'Progres', showBorder: _scrolled),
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
                  const NeoReveal(index: 0, child: _ProgressMasthead()),
                  const SizedBox(height: AppSizes.spaceMd),
                  NeoReveal(
                    index: 1,
                    child: _ProgressKpiBento(controller: c, result: r),
                  ),
                  const SizedBox(height: AppSizes.spaceLg),
                  NeoReveal(
                    index: 2,
                    child: _ThetaChartCard(
                      controller: c,
                      result: r,
                      history: hist,
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceLg),
                  if (r != null) ...<Widget>[
                    NeoReveal(
                      index: 3,
                      child: _SubConceptMasteryCard(controller: c),
                    ),
                    const SizedBox(height: AppSizes.spaceLg),
                  ],
                  NeoReveal(
                    index: r == null ? 3 : 4,
                    child: const SectionTitle(
                      'Riwayat Sesi Remedial',
                      icon: Icons.history_rounded,
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceMd),
                  if (c.sessions.isEmpty)
                    NeoReveal(
                      index: r == null ? 4 : 5,
                      child: const EmptyState(
                        icon: Icons.history_edu,
                        title: 'Belum ada sesi',
                        message:
                            'Riwayat post-test remedial akan muncul di sini.',
                      ),
                    )
                  else
                    for (int i = 0; i < c.sessions.length; i++)
                      Padding(
                        padding:
                            const EdgeInsets.only(bottom: AppSizes.spaceMd),
                        child: SessionTile(
                          title: c.sessions[i].title,
                          dateLabel: Formatters.shortDate(c.sessions[i].date),
                          subtitle: c.sessions[i].label,
                          score: c.sessions[i].score,
                          passed: c.sessions[i].passed,
                          onAction: () =>
                              Flows.openRemedial(context, c.sessions[i].nodeId),
                        ),
                      ),
                  const SizedBox(height: AppSizes.spaceSm),
                  _ProfileFooterCard(
                    profile: c.profile,
                    onReset: () => _reset(context),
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

class _ProgressMasthead extends StatelessWidget {
  const _ProgressMasthead();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const EyebrowLabel(
          label: 'ANALITIK KEMAMPUAN',
          color: AppColors.accentBlue,
        ),
        const SizedBox(height: AppSizes.spaceSm),
        Text.rich(
          TextSpan(
            text: 'Perkembangan belajarmu',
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
      ],
    );
  }
}

class _ProgressKpiBento extends StatelessWidget {
  const _ProgressKpiBento({required this.controller, required this.result});

  final AppController controller;
  final DiagnosticResult? result;

  @override
  Widget build(BuildContext context) {
    final DiagnosticResult? r = result;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            flex: 7,
            child: NeoCard(
              color: AppColors.accentBlue,
              padding: const EdgeInsets.all(AppSizes.spaceMd),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  const FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text('SKOR IRT (θ)', style: AppTextStyles.eyebrow),
                  ),
                  const SizedBox(height: AppSizes.spaceSm),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: r == null
                        ? const Text('–', style: AppTextStyles.statNumber)
                        : NeoCountUp(
                            value: r.theta,
                            builder: (_, double v) => Text(
                              Formatters.theta(v),
                              style: AppTextStyles.statNumber,
                            ),
                          ),
                  ),
                  const SizedBox(height: AppSizes.spaceXs),
                  Text(
                    r == null
                        ? 'Belum ada tes'
                        : controller.irt.proficiencyLabel(r.theta),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelMd,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSizes.spaceMd),
          Expanded(
            flex: 5,
            child: NeoCard(
              color: AppColors.surface,
              padding: const EdgeInsets.all(AppSizes.spaceMd),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child:
                              Text('KETUNTASAN', style: AppTextStyles.eyebrow),
                        ),
                      ),
                      const SizedBox(width: AppSizes.spaceXs),
                      ExcludeSemantics(
                        child: Container(
                          width: 24,
                          height: 24,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.accentGreen,
                            borderRadius: AppSizes.radius(6),
                            border: Border.all(
                              color: AppColors.ink,
                              width: AppSizes.borderThin,
                            ),
                          ),
                          child: const Icon(
                            Icons.verified_outlined,
                            size: 14,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.spaceSm),
                  Center(
                    child: NeoArcGauge(
                      fraction: controller.passedRatio,
                      centerValue:
                          '${controller.passedCount}/${controller.totalNodes}',
                      centerSuffix: 'tuntas',
                      size: 76,
                      semanticLabel:
                          'Ketuntasan ${controller.passedCount} dari ${controller.totalNodes} sub-konsep',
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
