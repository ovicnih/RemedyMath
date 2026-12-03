import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../controllers/quiz_controller.dart';
import '../../core/app_colors.dart';
import '../../core/app_motion.dart';
import '../../core/app_sizes.dart';
import '../../core/app_text_styles.dart';
import '../../core/formatters.dart';
import '../../models/models.dart';
import '../widgets/common.dart';

part 'quiz_sections.dart';
part 'quiz_navigator.dart';
part 'quiz_scratch_sheet.dart';

/// Halaman kuis (diagnostik maupun post-test). Mengembalikan daftar jawaban.
class QuizPage extends StatefulWidget {
  const QuizPage({
    super.key,
    required this.title,
    required this.badge,
    required this.questions,
    required this.duration,
    this.showHints = true,
  });

  final String title;
  final String badge;
  final List<Question> questions;
  final Duration duration;
  final bool showHints;

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  late final QuizController _controller;
  bool _scrolled = false;
  int _prevIndex = 0;
  int _direction = 1;

  @override
  void initState() {
    super.initState();
    _controller = QuizController(
      questions: widget.questions,
      duration: widget.duration,
      onTimeoutWithUnanswered: _showTimeoutDialog,
      onAutoSubmit: _popAnswers,
    )..addListener(_onControllerChanged);
  }

  void _onControllerChanged() {
    final int current = _controller.index;
    if (current != _prevIndex) {
      _direction = current > _prevIndex ? 1 : -1;
      _prevIndex = current;
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onControllerChanged)
      ..dispose();
    super.dispose();
  }

  bool _onScroll(ScrollNotification notification) {
    final bool next = notification.metrics.pixels > 4;
    if (next != _scrolled) {
      setState(() => _scrolled = next);
    }
    return false;
  }

  void _popAnswers(List<int?> answers) {
    if (!mounted) return;
    final NavigatorState nav = Navigator.of(context);
    final ModalRoute<dynamic>? quizRoute = ModalRoute.of(context);
    if (quizRoute != null && !quizRoute.isCurrent) {
      nav.popUntil((Route<dynamic> r) => r == quizRoute);
    }
    if (!mounted) return;
    nav.pop<List<int?>>(answers);
  }

  void _showTimeoutDialog() {
    if (!mounted) return;
    showDialog<void>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('Waktu habis'),
        content: Text(
          'Masih ${_controller.unansweredCount} soal belum dijawab. '
          'Lengkapi sebelum mengumpulkan.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Lanjut'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmFinish() async {
    final int unanswered = _controller.unansweredCount;
    final int flagged = _controller.flaggedCount;
    if (unanswered > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Masih ada $unanswered soal yang belum dijawab. Lengkapi '
            'semua jawaban sebelum mengumpulkan tes.',
          ),
        ),
      );
      _controller.jumpToFirstUnanswered();
      return;
    }

    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('Kumpulkan jawaban?'),
        content: Text(
          <String>[
            if (flagged > 0) '$flagged soal ditandai ragu-ragu.',
            'Jawaban akan dianalisis dengan metode IRT.',
          ].join('\n'),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Periksa lagi'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Kumpulkan'),
          ),
        ],
      ),
    );

    if (ok == true) {
      final List<int?>? result = _controller.tryFinish();
      if (result != null) _popAnswers(result);
    }
  }

  Future<void> _confirmExit() async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('Keluar dari tes?'),
        content: const Text('Progres jawaban pada sesi ini akan hilang.'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Lanjutkan tes'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      _controller.cancelSession();
      Navigator.of(context).pop<List<int?>>();
    }
  }

  Future<void> _openScratch() async {
    final int qIndex = _controller.index;
    final String? saved = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext ctx) => _ScratchSheet(
        questionNumber: qIndex + 1,
        initialText: _controller.currentNote,
      ),
    );
    if (saved != null && mounted) {
      _controller.setNote(qIndex, saved);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_controller.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: remediAppBar(
          context,
          widget.title,
          showBack: true,
          profileLocked: true,
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSizes.spaceLg),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: EmptyState(
                  icon: Icons.quiz_outlined,
                  title: 'Soal belum tersedia',
                  message: 'Belum ada butir soal untuk sesi ini.',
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

    final Duration swapDuration = AppMotion.of(context, AppMotion.questionSwap);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop && !_controller.finished) _confirmExit();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: remediAppBar(
          context,
          widget.title,
          showBack: true,
          profileLocked: true,
          showBorder: _scrolled,
        ),
        body: SafeArea(
          child: NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: ListenableBuilder(
              listenable: _controller,
              builder: (BuildContext context, _) {
                final Question q = _controller.currentQuestion!;
                final int total = _controller.total;
                final int idx = _controller.index;
                final bool last = _controller.isLast;

                return Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(
                        AppSizes.spaceLg,
                        AppSizes.spaceXs,
                        AppSizes.spaceLg,
                        AppSizes.space2xl,
                      ),
                      children: <Widget>[
                        _QuizHeading(
                          badge: widget.badge,
                          timeListenable: _controller.timeLeft,
                        ),
                        const SizedBox(height: AppSizes.spaceSm),
                        _ProgressCard(
                          index: idx,
                          total: total,
                          answered: _controller.answeredCount,
                          ratio: _controller.progressRatio,
                        ),
                        const SizedBox(height: AppSizes.spaceMd),
                        NeoDirectionalSwap(
                          itemKey: q.id,
                          direction: _direction,
                          duration: swapDuration,
                          slideFraction: 0.12,
                          child: Column(
                            key: ValueKey<String>(q.id),
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              _QuestionCard(
                                question: q,
                                showHint: widget.showHints,
                                hasNote: _controller.currentNote
                                    .trim()
                                    .isNotEmpty,
                                onScratch: _openScratch,
                              ),
                              const SizedBox(height: AppSizes.spaceMd),
                              for (int i = 0; i < q.options.length; i++)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppSizes.spaceSm,
                                  ),
                                  child: AnswerOption(
                                    letter: String.fromCharCode(65 + i),
                                    text: q.options[i],
                                    selected: _controller.currentAnswer == i,
                                    onTap: () => _controller.selectAnswer(i),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSizes.spaceXs),
                        _FooterPanel(
                          flagged: _controller.currentFlag,
                          last: last,
                          index: idx,
                          onToggleFlag: _controller.toggleFlag,
                          onNext: last ? _confirmFinish : _controller.next,
                          onPrev: _controller.prev,
                        ),
                        const SizedBox(height: AppSizes.spaceMd),
                        _QuestionNavigator(
                          total: total,
                          index: idx,
                          answers: _controller.answers,
                          flags: _controller.flags,
                          onSelect: _controller.goTo,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
