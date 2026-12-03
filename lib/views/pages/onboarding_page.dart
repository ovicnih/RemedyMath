import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../controllers/app_controller.dart';
import '../../core/app_colors.dart';
import '../../core/app_motion.dart';
import '../../core/app_sizes.dart';
import '../../core/app_text_styles.dart';
import '../../models/models.dart';
import '../widgets/common.dart';

part 'onboarding_auth_gate.dart';
part 'onboarding_class_pills.dart';
part 'onboarding_sections.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({
    super.key,
    this.playEntrySplash = false,
    this.onEntryCompleted,
  });

  /// Saat `true` (cold start User Baru), putar koreografi Varian A Slow-Mo:
  /// Stamp tengah (#141414 + math grid) → Header Glide + Neo-Brutal Sheet Rise
  /// → Stagger 6 kelompok konten Auth Gate.
  final bool playEntrySplash;
  final VoidCallback? onEntryCompleted;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage>
    with SingleTickerProviderStateMixin {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _school = TextEditingController();
  final FocusNode _nameFocus = FocusNode();
  final FocusNode _schoolFocus = FocusNode();

  late final AnimationController _entryCtrl;
  bool _entryStarted = false;
  bool _entryCompleted = false;

  String _kelas = 'SMA Kelas 10';
  bool _showSignupForm = false;
  bool _submitting = false;
  bool _submittedOnce = false;
  int _shakeCount = 0;

  @override
  void initState() {
    super.initState();
    final bool skipInitially = !widget.playEntrySplash;
    _entryCompleted = skipInitially;
    _entryCtrl = AnimationController(
      vsync: this,
      duration: AppMotion.entryAuthTotal,
      value: skipInitially ? 1.0 : 0.0,
    )..addStatusListener(_onEntryStatus);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_entryCompleted || _entryStarted) return;
    _entryStarted = true;
    if (!widget.playEntrySplash || AppMotion.isReduced(context)) {
      _entryCompleted = true;
      _entryCtrl.value = 1.0;
      widget.onEntryCompleted?.call();
    } else {
      _entryCtrl.forward();
    }
  }

  void _onEntryStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && !_entryCompleted) {
      if (mounted) {
        setState(() => _entryCompleted = true);
      } else {
        _entryCompleted = true;
      }
      widget.onEntryCompleted?.call();
    }
  }

  @override
  void dispose() {
    _entryCtrl
      ..removeStatusListener(_onEntryStatus)
      ..dispose();
    _name.dispose();
    _school.dispose();
    _nameFocus.dispose();
    _schoolFocus.dispose();
    super.dispose();
  }

  void _onGooglePressed() {
    HapticFeedback.selectionClick();
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Login Google belum tersedia pada mode offline. '
            'Gunakan Lanjutkan sebagai Tamu atau Daftar.',
          ),
        ),
      );
  }

  void _openSignup() {
    if (_submitting || _showSignupForm) return;
    HapticFeedback.selectionClick();
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() => _showSignupForm = true);
  }

  void _closeSignup() {
    if (_submitting || !_showSignupForm) return;
    HapticFeedback.selectionClick();
    FocusScope.of(context).unfocus();
    setState(() => _showSignupForm = false);
  }

  Future<void> _submitSignup() async {
    if (_submitting) return;
    if (!_submittedOnce) setState(() => _submittedOnce = true);
    if (!_form.currentState!.validate()) {
      HapticFeedback.mediumImpact();
      setState(() => _shakeCount++);
      _nameFocus.requestFocus();
      return;
    }
    setState(() => _submitting = true);
    try {
      await context.read<AppController>().saveProfile(
            UserProfile(
              name: _name.text.trim(),
              className: _kelas,
              school: _school.text.trim(),
            ),
          );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Widget _buildAuthStage(BuildContext context) {
    final bool reduced = AppMotion.isReduced(context);
    final bool animateEntry =
        widget.playEntrySplash && !reduced && !_entryCompleted;
    final int totalMs = AppMotion.entryAuthTotal.inMilliseconds;

    final Widget authBody = _AuthGateView(
      submitting: _submitting,
      onGoogleTap: _onGooglePressed,
      onGuestTap: _openSignup,
      onOpenSignup: _openSignup,
    );

    final Widget sheetContent = Column(
      children: <Widget>[
        const SizedBox(height: 10),
        const Center(child: NeoSheetGripBar()),
        const SizedBox(height: 4),
        Expanded(
          child: animateEntry
              ? NeoEntryStaggerScope(
                  progress: _entryCtrl,
                  totalMs: totalMs,
                  startMs: 2000,
                  stepMs: AppMotion.entryStaggerStep.inMilliseconds,
                  opacityMs: AppMotion.entryRevealOpacity.inMilliseconds,
                  slideMs: AppMotion.entryRevealSlide.inMilliseconds,
                  child: authBody,
                )
              : authBody,
        ),
      ],
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double safeTop = MediaQuery.paddingOf(context).top;
          final bool compact = constraints.maxHeight < 520;
          final double headerHeight =
              compact ? (safeTop + 76.0) : (safeTop + 124.0);
          final double targetScale = compact ? 0.72 : 0.84;
          final double targetRowCenterY =
              safeTop + (headerHeight - safeTop) / 2.0;
          // Lockup memiliki baris 64dp + tagline ~24dp di bawahnya,
          // jadi pusat baris utama terletak ~12dp di atas pusat Widget.
          final double targetLockupCenterY = targetRowCenterY + 12.0;
          final double screenCenterY = constraints.maxHeight / 2.0;
          final double glideDeltaY = targetLockupCenterY - screenCenterY;

          return AnimatedBuilder(
            animation: _entryCtrl,
            child: RepaintBoundary(
              child: NeoSheetSurface(
                topRadius: AppSizes.radiusSheet,
                borderWidth: AppSizes.borderSheet,
                child: sheetContent,
              ),
            ),
            builder: (_, Widget? risingSheet) {
              final double ms =
                  animateEntry ? _entryCtrl.value * totalMs : totalMs.toDouble();

              // Fase 1: Brand Stamp (0–1200ms)
              final double stampOp = animateEntry
                  ? AppMotion.easeSmooth.transform((ms / 800.0).clamp(0.0, 1.0))
                  : 1.0;
              final double stampMove = animateEntry
                  ? AppMotion.easeSmooth.transform((ms / 1100.0).clamp(0.0, 1.0))
                  : 1.0;

              // Fase 2: Header Glide + Sheet Rise (1200–2550ms)
              final double glideT = animateEntry
                  ? AppMotion.easePageFlow.transform(
                      ((ms - 1200.0) / 1350.0).clamp(0.0, 1.0),
                    )
                  : 1.0;
              final double taglineOp = animateEntry
                  ? 1.0 - ((ms - 1200.0) / 550.0).clamp(0.0, 1.0)
                  : 0.0;

              final double heroScale =
                  (0.90 + 0.10 * stampMove) * (1.0 - (1.0 - targetScale) * glideT);
              final double heroDy =
                  26.0 * (1.0 - stampMove) + glideDeltaY * glideT;

              return Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  const RepaintBoundary(
                    child: ColoredBox(
                      color: AppColors.ink,
                      child: CustomPaint(
                        painter: MathGridPainter(),
                        child: SizedBox.expand(),
                      ),
                    ),
                  ),
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.spaceLg,
                      ),
                      child: Opacity(
                        opacity: stampOp,
                        child: Transform.translate(
                          offset: Offset(0, heroDy),
                          child: Transform.scale(
                            scale: heroScale,
                            child: NeoSplashBrandLockup(
                              taglineOpacity: taglineOp,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: headerHeight,
                    bottom: 0,
                    child: FractionalTranslation(
                      translation: Offset(0.0, 1.02 * (1.0 - glideT)),
                      child: risingSheet!,
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Duration swapDuration = AppMotion.of(context, AppMotion.questionSwap);

    return PopScope(
      canPop: !_showSignupForm,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop && _showSignupForm) _closeSignup();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: NeoDirectionalSwap(
          itemKey: _showSignupForm,
          direction: _showSignupForm ? 1 : -1,
          duration: swapDuration,
          slideFraction: 0.12,
          child: _showSignupForm
              ? AnnotatedRegion<SystemUiOverlayStyle>(
                  key: const ValueKey<bool>(true),
                  value: SystemUiOverlayStyle.dark,
                  child: SafeArea(
                    child: _SignupFormView(
                      formKey: _form,
                      nameController: _name,
                      schoolController: _school,
                      nameFocus: _nameFocus,
                      schoolFocus: _schoolFocus,
                      selectedClass: _kelas,
                      submitting: _submitting,
                      submittedOnce: _submittedOnce,
                      shakeCount: _shakeCount,
                      onClassChanged: (String v) => setState(() => _kelas = v),
                      onBack: _closeSignup,
                      onSubmit: _submitSignup,
                    ),
                  ),
                )
              : KeyedSubtree(
                  key: const ValueKey<bool>(false),
                  child: _buildAuthStage(context),
                ),
        ),
      ),
    );
  }
}
