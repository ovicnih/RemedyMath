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

/// Tab Diagnostik: informasi tes adaptif, panduan ringkas, dan hasil terakhir.
class DiagnosticPage extends StatefulWidget {
  const DiagnosticPage({super.key});

  @override
  State<DiagnosticPage> createState() => _DiagnosticPageState();
}

class _DiagnosticPageState extends State<DiagnosticPage> {
  bool _scrolled = false;

  static const List<String> _rules = <String>[
    'Jawab setiap soal dengan jujur — tebakan membuat diagnosis kurang akurat.',
    'Gunakan fitur Coretan untuk menulis langkah pengerjaan.',
    'Tandai “Ragu-ragu” untuk soal yang ingin ditinjau ulang.',
    'Kemampuanmu (θ) dihitung dengan Model Rasch & akar masalah ditelusuri lewat peta prasyarat.',
  ];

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

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: remediAppBar(context, 'Diagnostik', showBorder: _scrolled),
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
                    child: _DiagnosticHeroHeader(
                      title: c.content.diagnosticTitle,
                      chapter: c.content.chapter,
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceMd),
                  NeoReveal(
                    index: 1,
                    child: _DiagnosticBentoStats(
                      questionCount: c.content.diagnosticQuestions.length,
                      durationMinutes: c.content.durationMinutes,
                      nodeCount: c.graph.nodes.length,
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceMd),
                  if (r == null)
                    NeoReveal(
                      index: 2,
                      child: NeoButton(
                        expand: true,
                        color: AppColors.accentYellow,
                        icon: Icons.play_arrow_rounded,
                        label: 'Mulai Tes Diagnostik',
                        onPressed: () => Flows.startDiagnostic(context),
                      ),
                    )
                  else ...<Widget>[
                    NeoReveal(
                      index: 2,
                      child: _LatestDiagnosticCard(
                        result: r,
                        rootCauseTitle:
                            c.rootCause?.title ?? 'Tidak ada akar masalah',
                        onTap: () => Navigator.of(context).push(
                          NeoPageRoute<void>(
                            builder: (_) => const DiagnosisResultPage(),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSizes.spaceMd),
                    NeoReveal(
                      index: 3,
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
                  const SizedBox(height: AppSizes.spaceLg),
                  NeoReveal(
                    index: r == null ? 3 : 4,
                    child: const _DiagnosticRulesCard(rules: _rules),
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

class _DiagnosticHeroHeader extends StatelessWidget {
  const _DiagnosticHeroHeader({
    required this.title,
    required this.chapter,
  });

  final String title;
  final String chapter;

  @override
  Widget build(BuildContext context) {
    final String cleanTitle =
        title.endsWith('.') ? title.substring(0, title.length - 1) : title;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const EyebrowLabel(
          label: 'TES DIAGNOSTIK ADAPTIF',
          color: AppColors.accentViolet,
        ),
        const SizedBox(height: AppSizes.spaceSm),
        Text.rich(
          TextSpan(
            text: cleanTitle,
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

class _DiagnosticBentoStats extends StatelessWidget {
  const _DiagnosticBentoStats({
    required this.questionCount,
    required this.durationMinutes,
    required this.nodeCount,
  });

  final int questionCount;
  final int durationMinutes;
  final int nodeCount;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            flex: 6,
            child: NeoCard(
              color: AppColors.surface,
              borderWidth: AppSizes.borderThick,
              shadowOffset: AppSizes.shadowOffset,
              padding: const EdgeInsets.all(AppSizes.spaceLg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.accentViolet,
                      borderRadius: AppSizes.radius(AppSizes.radiusChip),
                      border: Border.all(
                        color: AppColors.ink,
                        width: AppSizes.borderThin,
                      ),
                    ),
                    child: const Icon(
                      Icons.assignment_outlined,
                      size: 18,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceLg),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      NeoCountUp(
                        value: questionCount.toDouble(),
                        builder: (_, double v) => Text(
                          '${v.round()} Soal',
                          style: AppTextStyles.statNumber,
                        ),
                      ),
                      const SizedBox(height: AppSizes.spaceXs),
                      Text(
                        'Kalibrasi Rasch IRT',
                        style: AppTextStyles.labelSm.copyWith(
                          color: AppColors.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSizes.spaceMd),
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Expanded(
                  child: NeoCard(
                    color: AppColors.surfaceWarm,
                    borderWidth: AppSizes.borderThick,
                    shadowOffset: AppSizes.shadowOffset,
                    padding: const EdgeInsets.all(AppSizes.spaceMd),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        const Text('DURASI', style: AppTextStyles.eyebrow),
                        const SizedBox(height: AppSizes.spaceXs),
                        Text(
                          '$durationMinutes Menit',
                          style: AppTextStyles.titleMd,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.spaceMd),
                Expanded(
                  child: NeoCard(
                    color: AppColors.surface,
                    borderWidth: AppSizes.borderThick,
                    shadowOffset: AppSizes.shadowOffset,
                    padding: const EdgeInsets.all(AppSizes.spaceMd),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        const Text('CAKUPAN', style: AppTextStyles.eyebrow),
                        const SizedBox(height: AppSizes.spaceXs),
                        Text(
                          '$nodeCount Sub-konsep',
                          style: AppTextStyles.titleMd,
                        ),
                      ],
                    ),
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

class _LatestDiagnosticCard extends StatelessWidget {
  const _LatestDiagnosticCard({
    required this.result,
    required this.rootCauseTitle,
    required this.onTap,
  });

  final DiagnosticResult result;
  final String rootCauseTitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final int score = Formatters.score(result.accuracy);
    return NeoCard(
      color: AppColors.surfaceWarm,
      borderWidth: AppSizes.borderThick,
      shadowOffset: AppSizes.shadowOffset,
      semanticLabel: 'Lihat hasil diagnostik terakhir',
      onTap: onTap,
      child: Row(
        children: <Widget>[
          Container(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceSm),
            decoration: BoxDecoration(
              color: AppColors.accentViolet,
              borderRadius: AppSizes.radius(AppSizes.radiusChip),
              border: Border.all(
                color: AppColors.ink,
                width: AppSizes.borderThin,
              ),
            ),
            child: NeoCountUp(
              value: score.toDouble(),
              builder: (_, double v) => Text(
                '${v.round()}',
                style: AppTextStyles.statValue,
              ),
            ),
          ),
          const SizedBox(width: AppSizes.spaceMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'HASIL TERAKHIR · ${Formatters.shortDate(result.date).toUpperCase()}',
                  style: AppTextStyles.eyebrow.copyWith(
                    color: AppColors.inkMuted,
                  ),
                ),
                const SizedBox(height: AppSizes.spaceXs),
                Text(
                  'Skor $score/100 · θ = ${Formatters.theta(result.theta)}',
                  style: AppTextStyles.titleSm,
                ),
                Text(
                  rootCauseTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelSm.copyWith(
                    color: AppColors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.ink),
        ],
      ),
    );
  }
}

class _DiagnosticRulesCard extends StatelessWidget {
  const _DiagnosticRulesCard({required this.rules});

  final List<String> rules;

  @override
  Widget build(BuildContext context) {
    return NeoCard(
      color: AppColors.surface,
      padding: const EdgeInsets.all(AppSizes.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SectionTitle(
            'Panduan Pengerjaan',
            icon: Icons.rule_folder_outlined,
            style: AppTextStyles.titleMd,
          ),
          const SizedBox(height: AppSizes.spaceMd),
          for (int i = 0; i < rules.length; i++) ...<Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 28, minHeight: 26),
                  child: Container(
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWarm,
                      borderRadius: AppSizes.radius(6),
                      border: Border.all(
                        color: AppColors.ink,
                        width: AppSizes.borderThin,
                      ),
                    ),
                    child: Text(
                      '0${i + 1}',
                      style: AppTextStyles.caption.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSizes.spaceMd),
                Expanded(
                  child: Text(
                    rules[i],
                    style: AppTextStyles.bodyMd,
                  ),
                ),
              ],
            ),
            if (i < rules.length - 1) const SizedBox(height: AppSizes.spaceSm),
          ],
        ],
      ),
    );
  }
}
