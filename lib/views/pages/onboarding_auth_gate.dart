part of 'onboarding_page.dart';

class _AuthGateView extends StatelessWidget {
  const _AuthGateView({
    required this.submitting,
    required this.onGoogleTap,
    required this.onGuestTap,
    required this.onOpenSignup,
  });

  final bool submitting;
  final VoidCallback onGoogleTap;
  final VoidCallback onGuestTap;
  final VoidCallback onOpenSignup;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double minBodyHeight = math.max(
          0.0,
          constraints.maxHeight - (AppSizes.spaceLg + AppSizes.spaceXl),
        );
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.spaceLg,
            AppSizes.spaceLg,
            AppSizes.spaceLg,
            AppSizes.spaceXl,
          ),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 520,
                minHeight: minBodyHeight,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  NeoEntryStaggerItem(
                    index: 0,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text.rich(
                          TextSpan(
                            text: 'Mulai perjalanan\nbelajarmu',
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
                        const SizedBox(height: AppSizes.spaceSm),
                        Text(
                          'Temukan akar kesulitan aljabar lewat kalibrasi '
                          'IRT adaptif dan rute remedial personal.',
                          style: AppTextStyles.bodyMd.copyWith(
                            color: AppColors.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceLg),
                  const NeoEntryStaggerItem(
                    index: 1,
                    child: _FeatureBentoRow(),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: AppSizes.spaceXl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        NeoEntryStaggerItem(
                          index: 2,
                          child: _GoogleAuthButton(
                            enabled: !submitting,
                            onTap: onGoogleTap,
                          ),
                        ),
                        const SizedBox(height: AppSizes.spaceMd),
                        NeoEntryStaggerItem(
                          index: 3,
                          child: NeoButton(
                            expand: true,
                            color: AppColors.accentYellow,
                            icon: submitting
                                ? null
                                : Icons.arrow_forward_rounded,
                            label: submitting
                                ? 'Menyimpan...'
                                : 'Lanjutkan sebagai Tamu',
                            onPressed: submitting ? null : onGuestTap,
                          ),
                        ),
                        const SizedBox(height: AppSizes.spaceXs),
                        NeoEntryStaggerItem(
                          index: 4,
                          child: Center(
                            child: Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: AppSizes.spaceXs,
                              children: <Widget>[
                                Text(
                                  'Belum punya profil?',
                                  style: AppTextStyles.bodyMd.copyWith(
                                    color: AppColors.inkMuted,
                                  ),
                                ),
                                Semantics(
                                  button: true,
                                  enabled: !submitting,
                                  excludeSemantics: true,
                                  label: 'Daftar',
                                  child: InkWell(
                                    onTap: submitting ? null : onOpenSignup,
                                    borderRadius: AppSizes.radius(
                                      AppSizes.radiusChip,
                                    ),
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        minHeight: 48,
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSizes.spaceXs,
                                          vertical: AppSizes.spaceSm,
                                        ),
                                        child: Center(
                                          widthFactor: 1,
                                          child: Text(
                                            'Daftar',
                                            style: AppTextStyles.labelStrong
                                                .copyWith(
                                              decoration:
                                                  TextDecoration.underline,
                                              decorationColor:
                                                  AppColors.accentPink,
                                              decorationThickness: 2.5,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSizes.spaceXs),
                        const NeoEntryStaggerItem(
                          index: 5,
                          child: _PrivacyFooterNote(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _GoogleAuthButton extends StatelessWidget {
  const _GoogleAuthButton({
    required this.enabled,
    required this.onTap,
  });

  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return NeoCard(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.spaceMd,
        vertical: AppSizes.spaceSm + 4,
      ),
      semanticLabel: 'Masuk dengan Google, segera hadir di mode online',
      onTap: enabled ? onTap : null,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 28),
        child: const Row(
          children: <Widget>[
            ExcludeSemantics(child: _GoogleMarkIcon(size: 20)),
            SizedBox(width: AppSizes.spaceMd),
            Expanded(
              child: Text(
                'Masuk dengan Google',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.labelStrong,
              ),
            ),
            SizedBox(width: AppSizes.spaceSm),
            ExcludeSemantics(
              child: Pill(
                label: 'Segera',
                background: AppColors.surfaceWarm,
                bordered: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoogleMarkIcon extends StatelessWidget {
  const _GoogleMarkIcon({this.size = 20});

  final double size;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.square(size),
        painter: const _GoogleMarkPainter(),
      ),
    );
  }
}

class _GoogleMarkPainter extends CustomPainter {
  const _GoogleMarkPainter();

  static final Paint _bluePaint = Paint()
    ..color = AppColors.googleBlue
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.butt;
  static final Paint _redPaint = Paint()
    ..color = AppColors.googleRed
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.butt;
  static final Paint _yellowPaint = Paint()
    ..color = AppColors.googleYellow
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.butt;
  static final Paint _greenPaint = Paint()
    ..color = AppColors.googleGreen
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.butt;

  @override
  void paint(Canvas canvas, Size size) {
    final double stroke = size.width * 0.21;
    final double radius = (size.width - stroke) / 2;
    final Offset center = size.center(Offset.zero);
    final Rect oval = Rect.fromCircle(center: center, radius: radius);

    _redPaint.strokeWidth = stroke;
    _yellowPaint.strokeWidth = stroke;
    _greenPaint.strokeWidth = stroke;
    _bluePaint.strokeWidth = stroke;

    canvas.drawArc(oval, -2.55, 1.85, false, _redPaint);
    canvas.drawArc(oval, 2.55, 1.25, false, _yellowPaint);
    canvas.drawArc(oval, 0.72, 1.85, false, _greenPaint);
    canvas.drawArc(oval, -0.05, 0.80, false, _bluePaint);
    canvas.drawLine(
      center,
      Offset(center.dx + radius + stroke * 0.35, center.dy),
      _bluePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PrivacyFooterNote extends StatelessWidget {
  const _PrivacyFooterNote();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        const Icon(
          Icons.lock_outline_rounded,
          size: 14,
          color: AppColors.inkMuted,
        ),
        const SizedBox(width: AppSizes.spaceXs),
        Flexible(
          child: Text(
            'Data tersimpan lokal hanya di perangkat ini.',
            textAlign: TextAlign.center,
            style: AppTextStyles.labelSm.copyWith(color: AppColors.inkMuted),
          ),
        ),
      ],
    );
  }
}

class _FeatureBentoRow extends StatelessWidget {
  const _FeatureBentoRow();

  @override
  Widget build(BuildContext context) {
    final bool largeScale =
        MediaQuery.textScalerOf(context).scale(1.0) >= 1.25;

    const Widget card1 = _MiniFeatureCard(
      color: AppColors.surfaceWarm,
      badgeColor: AppColors.accentYellow,
      icon: Icons.quiz_outlined,
      title: '15 Soal',
      subtitle: 'Adaptif IRT',
    );
    const Widget card2 = _MiniFeatureCard(
      color: AppColors.surface,
      badgeColor: AppColors.accentViolet,
      icon: Icons.route_rounded,
      title: 'Peta Akar',
      subtitle: 'Rute Terarah',
    );

    if (largeScale) {
      return const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          card1,
          SizedBox(height: AppSizes.spaceSm),
          card2,
        ],
      );
    }

    return const IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(child: card1),
          SizedBox(width: AppSizes.spaceSm),
          Expanded(child: card2),
        ],
      ),
    );
  }
}

class _MiniFeatureCard extends StatelessWidget {
  const _MiniFeatureCard({
    required this.color,
    required this.badgeColor,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final Color color;
  final Color badgeColor;
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return NeoCard(
      color: color,
      borderWidth: AppSizes.borderThin,
      shadowOffset: AppSizes.shadowSmallOffset,
      padding: const EdgeInsets.all(AppSizes.spaceMd),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: badgeColor,
              borderRadius: AppSizes.radius(AppSizes.radiusChip),
              border: Border.all(
                color: AppColors.ink,
                width: AppSizes.borderThin,
              ),
            ),
            child: Icon(icon, size: 17, color: AppColors.ink),
          ),
          const SizedBox(width: AppSizes.spaceSm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleSm,
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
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
