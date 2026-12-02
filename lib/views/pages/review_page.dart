import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/app_controller.dart';
import '../../core/app_colors.dart';
import '../../core/app_sizes.dart';
import '../../core/app_text_styles.dart';
import '../../models/models.dart';
import '../widgets/common.dart';

/// Pembahasan lengkap soal diagnostik (netral tanpa panel benar/salah).
class ReviewPage extends StatefulWidget {
  const ReviewPage({super.key});

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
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
    final List<Question> qs = c.content.diagnosticQuestions;
    final Map<String, int?> byId = c.diagnosticAnswersByQuestionId;
    final bool hasResult = c.latestResult != null;

    if (qs.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: remediAppBar(context, 'Pembahasan Soal', showBack: true),
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.spaceLg),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: EmptyState(
                  icon: Icons.fact_check_outlined,
                  title: 'Belum ada soal pembahasan',
                  message: 'Bank soal diagnostik belum tersedia saat ini.',
                  action: NeoButton(
                    expand: true,
                    color: AppColors.accentYellow,
                    icon: Icons.arrow_back_rounded,
                    label: 'Kembali',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: remediAppBar(
        context,
        'Pembahasan Soal',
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
                  NeoReveal(
                    index: 0,
                    child: _ReviewHeader(
                      count: qs.length,
                      hasResult: hasResult,
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceLg),
                  for (int i = 0; i < qs.length; i++)
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: i == qs.length - 1 ? 0 : AppSizes.spaceMd,
                      ),
                      child: i < 4
                          ? NeoReveal(
                              index: i + 1,
                              child: _ReviewQuestionCard(
                                controller: c,
                                question: qs[i],
                                number: i + 1,
                                selectedIndex: byId[qs[i].id],
                              ),
                            )
                          : _ReviewQuestionCard(
                              controller: c,
                              question: qs[i],
                              number: i + 1,
                              selectedIndex: byId[qs[i].id],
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

class _ReviewHeader extends StatelessWidget {
  const _ReviewHeader({required this.count, required this.hasResult});

  final int count;
  final bool hasResult;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const EyebrowLabel(
          label: 'PEMBAHASAN DIAGNOSTIK',
          color: AppColors.accentBlue,
        ),
        const SizedBox(height: AppSizes.spaceSm),
        Text.rich(
          TextSpan(
            text: 'Tinjau langkahmu',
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
          '$count butir soal · jawabanmu beserta petunjuk konsep',
          style: AppTextStyles.bodyMd.copyWith(color: AppColors.inkMuted),
        ),
        if (!hasResult) ...<Widget>[
          const SizedBox(height: AppSizes.spaceMd),
          Container(
            padding: const EdgeInsets.all(AppSizes.spaceMd),
            decoration: BoxDecoration(
              color: AppColors.surfaceWarm,
              borderRadius: AppSizes.radius(AppSizes.radiusChip),
              border: Border.all(
                color: AppColors.ink,
                width: AppSizes.borderThin,
              ),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                ExcludeSemantics(
                  child: Icon(Icons.info_outline, size: 18, color: AppColors.ink),
                ),
                SizedBox(width: AppSizes.spaceSm),
                Expanded(
                  child: Text(
                    'Belum ada riwayat jawaban tersimpan — menampilkan daftar '
                    'soal dan petunjuk pengerjaan.',
                    style: AppTextStyles.labelMd,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _ReviewQuestionCard extends StatelessWidget {
  const _ReviewQuestionCard({
    required this.controller,
    required this.question,
    required this.number,
    required this.selectedIndex,
  });

  final AppController controller;
  final Question question;
  final int number;
  final int? selectedIndex;

  @override
  Widget build(BuildContext context) {
    final int? a = selectedIndex;
    final bool validAnswer =
        a != null && a >= 0 && a < question.options.length;
    final String answerText = validAnswer
        ? '${String.fromCharCode(65 + a)}. ${question.options[a]}'
        : '(kosong)';
    final String nodeTitle =
        controller.graph.node(question.nodeId)?.shortTitle ?? question.nodeId;

    return NeoCard(
      color: AppColors.surface,
      padding: const EdgeInsets.all(AppSizes.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Wrap(
            spacing: AppSizes.spaceSm,
            runSpacing: AppSizes.spaceXs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 30),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.spaceSm,
                    vertical: AppSizes.spaceXs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accentYellow,
                    borderRadius: AppSizes.radius(AppSizes.radiusChip),
                    border: Border.all(
                      color: AppColors.ink,
                      width: AppSizes.borderThin,
                    ),
                  ),
                  child: Text(
                    'Soal $number',
                    style: AppTextStyles.titleSm.copyWith(
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                ),
              ),
              Pill(
                label: question.category,
                background: AppColors.surfaceWarm,
                bordered: true,
              ),
            ],
          ),
          const SizedBox(height: AppSizes.spaceMd),
          Text(question.stem, style: AppTextStyles.titleSm),
          if (question.expression.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSizes.spaceMd),
            MathBox(question.expression),
          ],
          const SizedBox(height: AppSizes.spaceMd),
          Container(
            padding: const EdgeInsets.all(AppSizes.spaceMd),
            decoration: BoxDecoration(
              color: AppColors.surfaceWarm,
              borderRadius: AppSizes.radius(AppSizes.radiusChip),
              border: Border.all(
                color: AppColors.ink,
                width: AppSizes.borderThin,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'JAWABANMU',
                  style: AppTextStyles.eyebrow.copyWith(
                    color: AppColors.inkMuted,
                  ),
                ),
                const SizedBox(height: AppSizes.spaceXs),
                Text(answerText, style: AppTextStyles.mathInline),
              ],
            ),
          ),
          if (question.hint.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSizes.spaceSm),
            Container(
              padding: const EdgeInsets.all(AppSizes.spaceMd),
              decoration: BoxDecoration(
                color: AppColors.surfaceWarm,
                borderRadius: AppSizes.radius(AppSizes.radiusChip),
                border: Border.all(
                  color: AppColors.ink,
                  width: AppSizes.borderThin,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const ExcludeSemantics(
                    child: Icon(
                      Icons.lightbulb_outline,
                      size: 18,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(width: AppSizes.spaceSm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'PETUNJUK KONSEP',
                          style: AppTextStyles.eyebrow.copyWith(
                            color: AppColors.inkMuted,
                          ),
                        ),
                        const SizedBox(height: AppSizes.spaceXs),
                        Text(question.hint, style: AppTextStyles.labelMd),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSizes.spaceSm),
          Text(
            'Materi: $nodeTitle · Tingkat b = ${question.difficulty.toStringAsFixed(1)}',
            style: AppTextStyles.labelSm.copyWith(
              color: AppColors.inkMuted,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
