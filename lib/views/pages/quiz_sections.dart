part of 'quiz_page.dart';

/// Bar fokus ringkas (badge topik di kiri, timer di kanan) agar opsi A–D
/// lebih banyak tampil di atas lipatan layar 390×844.
class _QuizHeading extends StatelessWidget {
  const _QuizHeading({
    required this.badge,
    required this.timeListenable,
  });

  final String badge;
  final ValueNotifier<Duration> timeListenable;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: EyebrowLabel(label: badge, color: AppColors.surfaceWarm),
          ),
        ),
        const SizedBox(width: AppSizes.spaceSm),
        ValueListenableBuilder<Duration>(
          valueListenable: timeListenable,
          builder: (_, Duration time, __) => _TimerChip(time: time),
        ),
      ],
    );
  }
}

/// Chip timer Neo-Brutalist: hijau mint normal, coral pink + ikon seru saat <= 60 detik.
class _TimerChip extends StatelessWidget {
  const _TimerChip({required this.time});

  final Duration time;

  @override
  Widget build(BuildContext context) {
    final bool lowTime = time.inSeconds <= 60;
    return Semantics(
      label: 'Sisa waktu ${Formatters.duration(time)}'
          '${lowTime ? ', waktu hampir habis' : ''}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.spaceMd,
          vertical: AppSizes.spaceSm,
        ),
        decoration: BoxDecoration(
          color: lowTime ? AppColors.accentPink : AppColors.accentGreen,
          borderRadius: AppSizes.radius(AppSizes.radiusCard),
          border: Border.all(
            color: AppColors.ink,
            width: AppSizes.borderThick,
          ),
          boxShadow: AppSizes.shadowSmall,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              lowTime ? Icons.priority_high_rounded : Icons.schedule,
              size: 16,
              color: AppColors.ink,
            ),
            const SizedBox(width: AppSizes.spaceXs),
            Text(
              '${lowTime ? '! ' : ''}${Formatters.duration(time)}',
              style: AppTextStyles.labelStrong.copyWith(
                fontFeatures: const <FontFeature>[
                  FontFeature.tabularFigures(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kartu progres soal: biru editorial, nomor aktif, jumlah terjawab, bar 14dp.
class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.index,
    required this.total,
    required this.answered,
    required this.ratio,
  });

  final int index;
  final int total;
  final int answered;
  final double ratio;

  @override
  Widget build(BuildContext context) {
    return NeoCard(
      color: AppColors.accentBlue,
      padding: const EdgeInsets.all(AppSizes.spaceMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSizes.spaceSm,
            runSpacing: AppSizes.spaceXs,
            children: <Widget>[
              Text(
                'Soal ${index + 1} dari $total',
                style: AppTextStyles.titleMd.copyWith(
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
              Pill(
                label: '$answered/$total terjawab',
                background: AppColors.surface,
                bordered: true,
              ),
            ],
          ),
          const SizedBox(height: AppSizes.spaceSm),
          NeoProgressBar(
            value: ratio,
            height: 14,
            color: AppColors.accentYellow,
            duration: AppMotion.questionSwap,
          ),
        ],
      ),
    );
  }
}

/// Kartu soal putih bersih dengan pill Coretan + petunjuk dapat-dibuka.
class _QuestionCard extends StatefulWidget {
  const _QuestionCard({
    required this.question,
    required this.showHint,
    required this.hasNote,
    required this.onScratch,
  });

  final Question question;
  final bool showHint;
  final bool hasNote;
  final VoidCallback onScratch;

  @override
  State<_QuestionCard> createState() => _QuestionCardState();
}

class _QuestionCardState extends State<_QuestionCard> {
  bool _hintOpen = false;

  @override
  Widget build(BuildContext context) {
    final Question q = widget.question;
    final bool hasHint = widget.showHint && q.hint.isNotEmpty;

    return NeoCard(
      color: AppColors.surface,
      padding: const EdgeInsets.all(AppSizes.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: EyebrowLabel(
                    label: q.category,
                    color: AppColors.surfaceWarm,
                  ),
                ),
              ),
              const SizedBox(width: AppSizes.spaceSm),
              _ChipActionButton(
                icon: Icons.edit_note_rounded,
                label: widget.hasNote ? 'Coretan •' : 'Coretan',
                active: widget.hasNote,
                activeColor: AppColors.accentGreen,
                onTap: widget.onScratch,
              ),
            ],
          ),
          const SizedBox(height: AppSizes.spaceSm),
          Text(q.stem, style: AppTextStyles.titleMd),
          if (q.expression.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSizes.spaceMd),
            MathBox(q.expression),
          ],
          if (hasHint) ...<Widget>[
            const SizedBox(height: AppSizes.spaceMd),
            _ChipActionButton(
              icon: _hintOpen
                  ? Icons.lightbulb_rounded
                  : Icons.lightbulb_outline,
              label: _hintOpen ? 'Tutup petunjuk' : 'Petunjuk',
              active: _hintOpen,
              activeColor: AppColors.accentGreen,
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _hintOpen = !_hintOpen);
              },
            ),
            if (AppMotion.isReduced(context)) ...<Widget>[
              if (_hintOpen) ...<Widget>[
                const SizedBox(height: AppSizes.spaceSm),
                HintBox(q.hint),
              ],
            ] else
              AnimatedCrossFade(
                duration: AppMotion.questionSwap,
                firstCurve: AppMotion.easeOut,
                secondCurve: AppMotion.easeOut,
                sizeCurve: AppMotion.easeDrawer,
                alignment: Alignment.topCenter,
                crossFadeState: _hintOpen
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                firstChild: const SizedBox(width: double.infinity),
                secondChild: Padding(
                  padding: const EdgeInsets.only(top: AppSizes.spaceSm),
                  child: HintBox(q.hint),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _ChipActionButton extends StatelessWidget {
  const _ChipActionButton({
    required this.icon,
    required this.label,
    required this.active,
    required this.activeColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: AppSizes.radius(AppSizes.radiusChip),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: AnimatedContainer(
            duration: AppMotion.of(context, AppMotion.optionSelect),
            curve: AppMotion.easeOut,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.spaceMd,
              vertical: AppSizes.spaceXs,
            ),
            decoration: BoxDecoration(
              color: active ? activeColor : AppColors.surfaceWarm,
              borderRadius: AppSizes.radius(AppSizes.radiusChip),
              border: Border.all(
                color: AppColors.ink,
                width: AppSizes.borderThin,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(icon, size: 17, color: AppColors.ink),
                const SizedBox(width: AppSizes.spaceXs),
                Text(label, style: AppTextStyles.labelSm),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Panel aksi bawah: lanjut/selesai, toggle ragu-ragu, soal sebelumnya.
class _FooterPanel extends StatelessWidget {
  const _FooterPanel({
    required this.flagged,
    required this.last,
    required this.index,
    required this.onToggleFlag,
    required this.onNext,
    required this.onPrev,
  });

  final bool flagged;
  final bool last;
  final int index;
  final VoidCallback onToggleFlag;
  final VoidCallback onNext;
  final VoidCallback onPrev;

  @override
  Widget build(BuildContext context) {
    return NeoCard(
      color: AppColors.surface,
      padding: const EdgeInsets.all(AppSizes.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'Jawaban dapat diubah sebelum melanjutkan.',
            style: AppTextStyles.labelSm.copyWith(color: AppColors.inkMuted),
          ),
          const SizedBox(height: AppSizes.spaceMd),
          NeoButton(
            expand: true,
            color: last ? AppColors.accentGreen : AppColors.accentYellow,
            icon: last ? Icons.check_rounded : Icons.arrow_forward_rounded,
            label: last ? 'Selesai' : 'Soal berikutnya',
            onPressed: onNext,
          ),
          const SizedBox(height: AppSizes.spaceMd),
          Semantics(
            toggled: flagged,
            button: true,
            label: 'Ragu-ragu, tinjau nanti',
            excludeSemantics: true,
            child: InkWell(
              borderRadius: AppSizes.radius(AppSizes.radiusChip),
              onTap: () {
                HapticFeedback.selectionClick();
                onToggleFlag();
              },
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: AnimatedContainer(
                  duration: AppMotion.of(context, AppMotion.optionSelect),
                  curve: AppMotion.easeOut,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.spaceMd,
                    vertical: AppSizes.spaceSm,
                  ),
                  decoration: BoxDecoration(
                    color:
                        flagged ? AppColors.accentPink : AppColors.surfaceWarm,
                    borderRadius: AppSizes.radius(AppSizes.radiusChip),
                    border: Border.all(
                      color: AppColors.ink,
                      width: AppSizes.borderThin,
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      IgnorePointer(
                        child: Checkbox(
                          value: flagged,
                          onChanged: (_) {},
                        ),
                      ),
                      const SizedBox(width: AppSizes.spaceSm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const Text('Ragu-ragu',
                                style: AppTextStyles.titleSm),
                            Text(
                              'Tandai untuk ditinjau nanti',
                              style: AppTextStyles.labelSm.copyWith(
                                color: flagged
                                    ? AppColors.ink
                                    : AppColors.inkMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (AppMotion.isReduced(context)) ...<Widget>[
            if (index > 0) ...<Widget>[
              const SizedBox(height: AppSizes.spaceSm),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: onPrev,
                  icon: const Icon(Icons.arrow_back_rounded, size: 18),
                  label: const Text('Soal sebelumnya'),
                ),
              ),
            ],
          ] else
            AnimatedCrossFade(
              duration: AppMotion.questionSwap,
              firstCurve: AppMotion.easeOut,
              secondCurve: AppMotion.easeOut,
              sizeCurve: AppMotion.easeDrawer,
              alignment: Alignment.topCenter,
              crossFadeState: index > 0
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              firstChild: const SizedBox(width: double.infinity),
              secondChild: Padding(
                padding: const EdgeInsets.only(top: AppSizes.spaceSm),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: onPrev,
                    icon: const Icon(Icons.arrow_back_rounded, size: 18),
                    label: const Text('Soal sebelumnya'),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
