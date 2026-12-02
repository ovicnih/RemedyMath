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
import 'review_page.dart';

part 'diagnosis_result_sections.dart';

/// Halaman hasil diagnosis: skor diagnostik, estimasi θ, akar masalah,
/// rute pemulihan personal, dan akses ke pembahasan soal.
class DiagnosisResultPage extends StatefulWidget {
  const DiagnosisResultPage({super.key});

  @override
  State<DiagnosisResultPage> createState() => _DiagnosisResultPageState();
}

class _DiagnosisResultPageState extends State<DiagnosisResultPage> {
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
    if (r == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: remediAppBar(context, 'Hasil Diagnosis', showBack: true),
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.spaceLg),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: EmptyState(
                  icon: Icons.assignment_outlined,
                  title: 'Belum ada hasil',
                  message: 'Kerjakan tes diagnostik terlebih dahulu.',
                  action: NeoButton(
                    expand: true,
                    color: AppColors.accentYellow,
                    icon: Icons.play_arrow_rounded,
                    label: 'Mulai Tes Diagnostik',
                    onPressed: () => Flows.startDiagnostic(context),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final ConceptNode? root = c.rootCause;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: remediAppBar(
        context,
        'Hasil Diagnosis',
        showBack: true,
        showBorder: _scrolled,
      ),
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
                  const NeoReveal(index: 0, child: _Heading()),
                  const SizedBox(height: AppSizes.spaceMd),
                  NeoReveal(
                    index: 1,
                    child: _ScoreCard(controller: c, result: r),
                  ),
                  const SizedBox(height: AppSizes.spaceMd),
                  NeoReveal(
                    index: 2,
                    child: _SummaryBentoRow(controller: c, result: r),
                  ),
                  const SizedBox(height: AppSizes.spaceMd),
                  NeoReveal(
                    index: 3,
                    child: NeoButton(
                      expand: true,
                      color: AppColors.surface,
                      shadowOffset: AppSizes.shadowSmallOffset,
                      icon: Icons.fact_check_outlined,
                      label: 'Lihat pembahasan lengkap soal',
                      onPressed: () => Navigator.of(context).push(
                        NeoPageRoute<void>(
                          builder: (_) => const ReviewPage(),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceLg),
                  if (root == null)
                    const NeoReveal(
                      index: 4,
                      child: EmptyState(
                        icon: Icons.emoji_events_outlined,
                        title: 'Tidak ada akar masalah',
                        message: 'Seluruh sub-konsep sudah dikuasai (≥ 60%). '
                            'Pertahankan dan lanjutkan ke materi berikutnya!',
                      ),
                    )
                  else ...<Widget>[
                    NeoReveal(
                      index: 4,
                      child: _RootCauseCard(controller: c, root: root),
                    ),
                    const SizedBox(height: AppSizes.spaceLg),
                    NeoReveal(
                      index: 5,
                      child: _RouteCard(controller: c, result: r, root: root),
                    ),
                    const SizedBox(height: AppSizes.spaceLg),
                    const NeoReveal(index: 6, child: _EncourageCard()),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const EyebrowLabel(
          label: 'ANALISIS DIAGNOSTIK',
          color: AppColors.accentViolet,
        ),
        const SizedBox(height: AppSizes.spaceSm),
        Text.rich(
          TextSpan(
            children: <InlineSpan>[
              const TextSpan(text: 'Peta kemampuanmu'),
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

class _ScoreCard extends StatelessWidget {
  const _ScoreCard({required this.controller, required this.result});

  final AppController controller;
  final DiagnosticResult result;

  @override
  Widget build(BuildContext context) {
    final int score = Formatters.score(result.accuracy);
    final bool strong = controller.irt.isMastered(result.theta);

    return NeoCard(
      color: AppColors.accentViolet,
      padding: const EdgeInsets.all(AppSizes.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text('SKOR DIAGNOSTIK', style: AppTextStyles.eyebrow),
          const SizedBox(height: AppSizes.spaceXs),
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: AppSizes.spaceSm,
              runSpacing: AppSizes.spaceXs,
              children: <Widget>[
                const Text(
                  'Hasil Evaluasi',
                  style: AppTextStyles.titleLg,
                ),
                NeoCountUp(
                  value: score.toDouble(),
                  builder: (_, double v) => Text(
                    '${v.round()}/100',
                    style: AppTextStyles.displayNum,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.spaceMd),
          NeoProgressBar(
            value: result.accuracy,
            height: 14,
            color: strong ? AppColors.accentGreen : AppColors.accentYellow,
          ),
          const SizedBox(height: AppSizes.spaceMd),
          Pill(
            label: strong
                ? 'Konsep dasar sudah kuat'
                : 'Perlu penguatan konsep dasar',
            icon: strong ? Icons.verified_outlined : Icons.trending_up,
            background: strong ? AppColors.accentGreen : AppColors.surface,
            bordered: true,
          ),
        ],
      ),
    );
  }
}

class _SummaryBentoRow extends StatelessWidget {
  const _SummaryBentoRow({required this.controller, required this.result});

  final AppController controller;
  final DiagnosticResult result;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            flex: 5,
            child: NeoCard(
              color: AppColors.surface,
              borderWidth: AppSizes.borderThick,
              shadowOffset: AppSizes.shadowOffset,
              padding: const EdgeInsets.all(AppSizes.spaceMd),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  const Text('JAWABAN BENAR', style: AppTextStyles.eyebrow),
                  const SizedBox(height: AppSizes.spaceSm),
                  NeoCountUp(
                    value: result.diagnosticCorrect.toDouble(),
                    builder: (_, double v) => Text(
                      '${v.round()}/${result.diagnosticTotal}',
                      style: AppTextStyles.statNumber,
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceXs),
                  Text(
                    'Akurasi ${Formatters.percent(result.accuracy)}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelMd.copyWith(
                      color: AppColors.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSizes.spaceMd),
          Expanded(
            flex: 6,
            child: NeoCard(
              color: AppColors.accentBlue,
              borderWidth: AppSizes.borderThick,
              shadowOffset: AppSizes.shadowOffset,
              padding: const EdgeInsets.all(AppSizes.spaceMd),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  const Text('SKOR IRT (θ)', style: AppTextStyles.eyebrow),
                  const SizedBox(height: AppSizes.spaceSm),
                  NeoCountUp(
                    value: result.theta,
                    builder: (_, double v) => Text(
                      Formatters.theta(v),
                      style: AppTextStyles.statNumber,
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceXs),
                  Text(
                    '${controller.irt.levelLabel(result.theta)} · Adaptif',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelMd,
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
