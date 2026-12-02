import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../controllers/app_controller.dart';
import '../core/app_colors.dart';
import '../core/app_motion.dart';
import '../core/app_sizes.dart';
import '../core/app_text_styles.dart';
import '../core/neo_page_route.dart';
import '../models/models.dart';
import 'pages/diagnosis_result_page.dart';
import 'pages/quiz_page.dart';
import 'pages/remedial_page.dart';
import 'widgets/common.dart';

/// Alur lintas halaman.
class Flows {
  const Flows._();

  static Future<void> startDiagnostic(BuildContext context) async {
    final AppController c = context.read<AppController>();
    final NavigatorState nav = Navigator.of(context);
    final List<int?>? answers = await nav.push<List<int?>>(
      NeoPageRoute<List<int?>>(
        style: NeoRouteStyle.slideUp,
        fullscreenDialog: true,
        builder: (_) => QuizPage(
          title: 'Diagnostik',
          badge: '${c.content.topic} • ${c.profile?.className ?? 'SMA Kelas 10'}',
          questions: c.content.diagnosticQuestions,
          duration: Duration(minutes: c.content.durationMinutes),
          showHints: true,
        ),
      ),
    );
    if (answers == null) return;
    await c.submitDiagnostic(answers);
    if (!nav.mounted) return;
    await nav.push(
      NeoPageRoute<void>(builder: (_) => const DiagnosisResultPage()),
    );
  }

  /// Membuka halaman materi node.
  ///
  /// Penguncian rute berurutan diberlakukan DI SINI (audit §6) sehingga
  /// semua jalur masuk — kartu rute, tab Remedial, riwayat sesi — memakai
  /// satu mekanisme yang sama, bukan hanya kartu yang tampak abu-abu.
  static Future<void> openRemedial(BuildContext context, String nodeId) async {
    final AppController c = context.read<AppController>();
    final NavigatorState nav = Navigator.of(context);
    if (!c.isRouteUnlocked(nodeId)) {
      final String blocker = c.routeBlockerTitle(nodeId);
      await showDialog<void>(
        context: nav.context,
        builder: (BuildContext ctx) => AlertDialog(
          icon: const Icon(Icons.lock_outline, color: AppColors.accentPink),
          title: const Text('Materi masih terkunci'),
          content: Text(
            blocker.isEmpty
                ? 'Selesaikan materi-langkah sebelumnya untuk membuka materi ini.'
                : 'Tuntaskan "$blocker" lebih dahulu — tonton video sampai '
                    'selesai dan lulus post-testnya — untuk membuka materi ini.',
          ),
          actionsPadding: const EdgeInsets.fromLTRB(
            AppSizes.spaceLg,
            0,
            AppSizes.spaceLg,
            AppSizes.spaceLg,
          ),
          actions: <Widget>[
            NeoButton(
              expand: true,
              compact: true,
              color: AppColors.accentYellow,
              shadowOffset: AppSizes.shadowSmallOffset,
              label: 'Mengerti',
              onPressed: () => Navigator.of(ctx).pop(),
            ),
          ],
        ),
      );
      return;
    }
    await nav.push(
      NeoPageRoute<void>(builder: (_) => RemedialPage(nodeId: nodeId)),
    );
  }

  static Future<void> startPostTest(BuildContext context, String nodeId) async {
    final AppController c = context.read<AppController>();
    final NavigatorState nav = Navigator.of(context);
    final List<Question> qs = c.content.postTests[nodeId] ?? <Question>[];
    if (qs.isEmpty) return;
    final ConceptNode? node = c.graph.node(nodeId);
    final List<int?>? answers = await nav.push<List<int?>>(
      NeoPageRoute<List<int?>>(
        style: NeoRouteStyle.slideUp,
        fullscreenDialog: true,
        builder: (_) => QuizPage(
          title: 'Post-Test',
          badge: 'Post-Test • ${node?.shortTitle ?? ''}',
          questions: qs,
          duration: const Duration(minutes: 5),
          showHints: false,
        ),
      ),
    );
    if (answers == null) return;
    final RemedialSession s = await c.submitPostTest(nodeId, answers);
    if (!nav.mounted) return;
    if (s.passed) HapticFeedback.heavyImpact();
    await showDialog<void>(
      context: nav.context,
      builder: (BuildContext ctx) {
        final Duration badgeDuration =
            AppMotion.of(ctx, AppMotion.unlockReveal);
        final Widget stampBadge = Container(
          width: 56,
          height: 56,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: s.passed ? AppColors.accentGreen : AppColors.accentPink,
            borderRadius: AppSizes.radius(AppSizes.radiusChip),
            border: Border.all(
              color: AppColors.ink,
              width: AppSizes.borderThick,
            ),
          ),
          child: Icon(
            s.passed ? Icons.verified : Icons.replay_circle_filled_outlined,
            size: 32,
            color: AppColors.ink,
          ),
        );
        final Widget animatedBadge = badgeDuration == Duration.zero
            ? stampBadge
            : TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0.72, end: 1.0),
                duration: badgeDuration,
                curve: AppMotion.springSnap,
                child: stampBadge,
                builder: (_, double scale, Widget? child) => Transform.scale(
                  scale: scale,
                  child: child,
                ),
              );

        return AlertDialog(
          scrollable: true,
          icon: s.passed
              ? NeoCelebrationBurst(child: animatedBadge)
              : animatedBadge,
          title: Text(s.passed ? 'Konsep Tuntas!' : 'Belum Tuntas'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Text('Skor post-test', style: AppTextStyles.bodyMd),
              Text('${s.score}/100', style: AppTextStyles.statValue),
              const SizedBox(height: 8),
              Text(
                'Skor Kemampuan IRT terbaru: θ = ${c.latestResult?.theta.toStringAsFixed(2) ?? '-'}',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMd,
              ),
              const SizedBox(height: 8),
              Text(
                s.passed
                    ? 'Hebat! Lanjutkan ke materi berikutnya pada rute belajarmu.'
                    : 'Pelajari ulang konsep dan poin kunci, lalu coba lagi.',
                textAlign: TextAlign.center,
                style: AppTextStyles.labelMd.copyWith(color: AppColors.ink),
              ),
            ],
          ),
          actionsPadding: const EdgeInsets.fromLTRB(
            AppSizes.spaceLg,
            0,
            AppSizes.spaceLg,
            AppSizes.spaceLg,
          ),
          actions: <Widget>[
            NeoButton(
              expand: true,
              compact: true,
              color: AppColors.accentYellow,
              shadowOffset: AppSizes.shadowSmallOffset,
              label: 'Kembali ke Beranda',
              onPressed: () => Navigator.of(ctx).pop(),
            ),
          ],
        );
      },
    );
    c.setTab(0);
    if (!nav.mounted) return;
    nav.popUntil((Route<dynamic> r) => r.isFirst);
  }
}
