import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../controllers/app_controller.dart';
import '../../core/app_colors.dart';
import '../../core/app_motion.dart';
import '../../core/app_sizes.dart';
import '../../core/app_text_styles.dart';
import '../../core/neo_page_route.dart';
import '../../models/models.dart';
import '../flows.dart';
import '../widgets/common.dart';
import 'diagnosis_result_page.dart';

/// Halaman materi prasyarat: video pembelajaran, poin kunci, status penguasaan,
/// dan gerbang post-test.
class RemedialPage extends StatefulWidget {
  const RemedialPage({super.key, required this.nodeId});
  final String nodeId;

  @override
  State<RemedialPage> createState() => _RemedialPageState();
}

class _RemedialPageState extends State<RemedialPage> {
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
    final ConceptNode? n = c.graph.node(widget.nodeId);
    if (n == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: remediAppBar(context, 'Materi', showBack: true),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSizes.spaceLg),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: EmptyState(
                  icon: Icons.menu_book_outlined,
                  title: 'Materi tidak ditemukan',
                  message:
                      'Konsep yang dipilih tidak tersedia di peta materi saat ini.',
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

    final List<String> path = c.latestResult?.learningPath ?? <String>[];
    final int pos = path.indexOf(widget.nodeId);
    final bool studied = c.isStudied(widget.nodeId);
    final RemedialSession? session = c.sessionFor(widget.nodeId);
    final int ptCount = c.content.postTests[widget.nodeId]?.length ?? 0;
    final bool showManualStudyBtn =
        !studied && (n.videoId == null || n.videoId!.isEmpty);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: remediAppBar(
        context,
        'Materi',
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
                    child: _StepHeading(
                      label: pos >= 0
                          ? 'Langkah ${pos + 1}/${path.length} · Materi'
                          : 'Penguatan konsep · Level ${n.level}',
                      title: n.shortTitle,
                      subtitle: 'Materi perbaikan · ${c.content.topic}',
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceLg),
                  NeoReveal(
                    index: 1,
                    child: VideoLessonPlayer(
                      nodeId: n.id,
                      videoId: n.videoId,
                      lessonTitle: n.lessonTitle,
                      summary: n.summary,
                      completed: studied,
                      onCompleted: () => c.markStudied(n.id),
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceLg),
                  NeoReveal(
                    index: 2,
                    child: KeyPointList(points: n.keyPoints),
                  ),
                  const SizedBox(height: AppSizes.spaceLg),
                  if (showManualStudyBtn) ...<Widget>[
                    NeoReveal(
                      index: 3,
                      child: NeoButton(
                        expand: true,
                        color: AppColors.accentBlue,
                        icon: Icons.check_circle_outline,
                        label: 'Tandai sudah dipelajari',
                        onPressed: () => c.markStudied(n.id),
                      ),
                    ),
                    const SizedBox(height: AppSizes.spaceLg),
                  ],
                  NeoReveal(
                    index: showManualStudyBtn ? 4 : 3,
                    child: _PostTestCta(
                      studied: studied,
                      count: ptCount,
                      session: session,
                      onStart: () => Flows.startPostTest(context, widget.nodeId),
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceMd),
                  const _IrtNote(),
                  const SizedBox(height: AppSizes.spaceSm),
                  Center(
                    child: TextButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        NeoPageRoute<void>(
                          builder: (_) => const DiagnosisResultPage(),
                        ),
                      ),
                      icon: const Icon(Icons.analytics_outlined, size: 18),
                      label: Text(
                        'Lihat kembali hasil diagnosis',
                        style: AppTextStyles.labelStrong.copyWith(
                          decoration: TextDecoration.underline,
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

/// Header langkah: eyebrow langkah, judul bertitik pink, sub materi.
class _StepHeading extends StatelessWidget {
  const _StepHeading({
    required this.label,
    required this.title,
    required this.subtitle,
  });

  final String label;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final String cleanTitle =
        title.endsWith('.') ? title.substring(0, title.length - 1) : title;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        EyebrowLabel(label: label, color: AppColors.accentYellow),
        const SizedBox(height: AppSizes.spaceSm),
        Text.rich(
          TextSpan(
            children: <InlineSpan>[
              TextSpan(text: cleanTitle),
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
          subtitle,
          style: AppTextStyles.bodyMd.copyWith(color: AppColors.inkMuted),
        ),
      ],
    );
  }
}

/// CTA post-test: terkunci sampai video selesai; saat [studied] berubah menjadi
/// `true`, memainkan micro-reward *unlock* satu kali jalan tanpa perulangan.
class _PostTestCta extends StatefulWidget {
  const _PostTestCta({
    required this.studied,
    required this.count,
    required this.session,
    required this.onStart,
  });

  final bool studied;
  final int count;
  final RemedialSession? session;
  final VoidCallback onStart;

  @override
  State<_PostTestCta> createState() => _PostTestCtaState();
}

class _PostTestCtaState extends State<_PostTestCta>
    with SingleTickerProviderStateMixin {
  late final AnimationController _unlockCtrl;
  late final Animation<double> _ctaScale;

  @override
  void initState() {
    super.initState();
    _unlockCtrl = AnimationController(
      vsync: this,
      duration: AppMotion.unlockReveal,
    );
    _ctaScale = TweenSequence<double>(<TweenSequenceItem<double>>[
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 1.0, end: 1.035)
            .chain(CurveTween(curve: AppMotion.easeOut)),
        weight: 45,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 1.035, end: 1.0)
            .chain(CurveTween(curve: AppMotion.springSnap)),
        weight: 55,
      ),
    ]).animate(_unlockCtrl);
  }

  @override
  void didUpdateWidget(covariant _PostTestCta oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.studied && widget.studied && widget.count > 0) {
      HapticFeedback.mediumImpact();
      if (!AppMotion.isReduced(context)) {
        _unlockCtrl.forward(from: 0.0);
      }
    }
  }

  @override
  void dispose() {
    _unlockCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool studied = widget.studied;
    final int count = widget.count;
    final RemedialSession? session = widget.session;
    final Duration unlockDuration =
        AppMotion.of(context, AppMotion.unlockReveal);
    final bool reduced = AppMotion.isReduced(context);

    final String description;
    if (count == 0) {
      description = 'Belum ada soal post-test untuk konsep ini.';
    } else if (studied) {
      description = 'Post-test adaptif $count soal memastikan tidak ada celah '
          'konsep yang tertinggal.';
    } else {
      description = 'Tonton video sampai selesai untuk membuka post-test.';
    }

    final Widget ctaButton = NeoButton(
      expand: true,
      color: studied && count > 0 ? AppColors.accentYellow : AppColors.surface,
      icon: studied ? Icons.arrow_forward_rounded : Icons.lock_outline,
      label: 'Mulai post-test',
      onPressed: studied && count > 0 ? widget.onStart : null,
    );

    return NeoCard(
      color: studied ? AppColors.surfaceWarm : AppColors.surface,
      padding: const EdgeInsets.all(AppSizes.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              ExcludeSemantics(
                child: AnimatedSwitcher(
                  duration: unlockDuration,
                  switchInCurve: AppMotion.springSnap,
                  switchOutCurve: AppMotion.easeOut,
                  transitionBuilder: (Widget child, Animation<double> anim) {
                    if (reduced) return child;
                    return FadeTransition(
                      opacity: anim,
                      child: ScaleTransition(
                        scale: Tween<double>(begin: 0.85, end: 1.0)
                            .animate(anim),
                        child: child,
                      ),
                    );
                  },
                  child: Container(
                    key: ValueKey<bool>(studied),
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: studied
                          ? AppColors.accentYellow
                          : AppColors.surfaceWarm,
                      borderRadius: AppSizes.radius(AppSizes.radiusChip),
                      border: Border.all(
                        color: AppColors.ink,
                        width: AppSizes.borderThin,
                      ),
                    ),
                    child: Icon(
                      studied ? Icons.quiz_outlined : Icons.lock_outline,
                      size: 17,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSizes.spaceSm),
              const Expanded(
                child: Text(
                  'Siap uji pemahaman?',
                  style: AppTextStyles.titleMd,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.spaceSm),
          Text(
            description,
            style: AppTextStyles.bodyMd.copyWith(color: AppColors.inkMuted),
          ),
          const SizedBox(height: AppSizes.spaceLg),
          if (reduced)
            ctaButton
          else
            AnimatedBuilder(
              animation: _unlockCtrl,
              child: ctaButton,
              builder: (_, Widget? child) => Transform.scale(
                scale: _ctaScale.value,
                child: child,
              ),
            ),
          if (session != null) ...<Widget>[
            const SizedBox(height: AppSizes.spaceLg),
            _PostTestResultStrip(session: session),
          ],
        ],
      ),
    );
  }
}

/// Catatan IRT di bawah CTA.
class _IrtNote extends StatelessWidget {
  const _IrtNote();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        const Icon(Icons.trending_up, size: 16, color: AppColors.ink),
        const SizedBox(width: AppSizes.spaceSm),
        Flexible(
          child: Text(
            'Selesaikan post-test untuk memperbarui Skor Kemampuan IRT kamu',
            textAlign: TextAlign.center,
            style: AppTextStyles.labelSm.copyWith(color: AppColors.inkMuted),
          ),
        ),
      ],
    );
  }
}

/// Strip hasil post-test terakhir di dalam CTA.
class _PostTestResultStrip extends StatelessWidget {
  const _PostTestResultStrip({required this.session});

  final RemedialSession session;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.spaceMd),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppSizes.radius(AppSizes.radiusChip),
        border: Border.all(color: AppColors.ink, width: AppSizes.borderThin),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color:
                  session.passed ? AppColors.accentGreen : AppColors.accentPink,
              borderRadius: AppSizes.radius(AppSizes.radiusChip),
              border: Border.all(
                color: AppColors.ink,
                width: AppSizes.borderThin,
              ),
            ),
            child: Icon(
              session.passed
                  ? Icons.verified_outlined
                  : Icons.replay_circle_filled_outlined,
              size: 20,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(width: AppSizes.spaceMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Hasil post-test terakhir: ${session.score}%',
                  style: AppTextStyles.titleSm,
                ),
                const SizedBox(height: 2),
                Text(
                  session.passed
                      ? 'Tuntas (ambang 60% lulus) — materi sudah boleh '
                          'dilewati.'
                      : 'Belum tuntas (ambang 60%) — pelajari ulang lalu coba '
                          'lagi.',
                  style: AppTextStyles.labelSm.copyWith(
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
