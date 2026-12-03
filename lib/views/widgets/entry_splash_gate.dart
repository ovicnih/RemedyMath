import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_colors.dart';
import '../../core/app_motion.dart';
import '../../core/app_sizes.dart';
import 'neo_sheet_motion.dart';

/// Gerbang splash masuk User Lama (Varian A 0.4× Slow-Mo ~3.0s):
///
/// - **Fase 1 (`0–1050ms`):** Stamp lockup brand di tengah latar Ink `#141414` +
///   *math grid* `28dp` dengan `AppMotion.easeSmooth`.
/// - **Fase 2 (`1050–2400ms`):** *Sheet* `#FFFDF5` ber-outline `3dp` & radius
///   `28dp` meluncur naik penuh hingga `top: 0`, sementara lockup memudar ke atas.
/// - **Fase 2b (`2400–2850ms`):** Sudut (`28dp → 0`) & border (`3dp → 0`)
///   merata halus lalu lapisan splash dilepas total agar 100% menyisakan
///   `RootShell` asli tanpa artefak header splash.
/// - **Fase 3 (`1300–2950ms`):** Komponen Beranda & dock menyusul via
///   [NeoEntryStaggerScope].
class EntryDashSplashGate extends StatefulWidget {
  const EntryDashSplashGate({
    super.key,
    required this.child,
    this.playSplash = true,
    this.onCompleted,
  });

  final Widget child;
  final bool playSplash;
  final VoidCallback? onCompleted;

  @override
  State<EntryDashSplashGate> createState() => _EntryDashSplashGateState();
}

class _EntryDashSplashGateState extends State<EntryDashSplashGate>
    with SingleTickerProviderStateMixin {
  final GlobalKey _childKey = GlobalKey();
  late final AnimationController _ctrl;
  bool _settled = false;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _settled = !widget.playSplash;
    _ctrl = AnimationController(
      vsync: this,
      duration: AppMotion.entryDashTotal,
      value: _settled ? 1.0 : 0.0,
    )..addStatusListener(_onStatusChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_settled || _started) return;
    _started = true;
    if (AppMotion.isReduced(context) || !widget.playSplash) {
      _settled = true;
      _ctrl.value = 1.0;
      widget.onCompleted?.call();
    } else {
      _ctrl.forward();
    }
  }

  void _onStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed && !_settled) {
      if (mounted) {
        setState(() => _settled = true);
      } else {
        _settled = true;
      }
      widget.onCompleted?.call();
    }
  }

  @override
  void dispose() {
    _ctrl
      ..removeStatusListener(_onStatusChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Widget destination = KeyedSubtree(
      key: _childKey,
      child: widget.child,
    );

    if (_settled || !widget.playSplash || AppMotion.isReduced(context)) {
      return destination;
    }

    final int totalMs = AppMotion.entryDashTotal.inMilliseconds;

    return AnimatedBuilder(
      animation: _ctrl,
      child: RepaintBoundary(
        child: NeoEntryStaggerScope(
          progress: _ctrl,
          totalMs: totalMs,
          startMs: 1300,
          stepMs: AppMotion.entryStaggerStep.inMilliseconds,
          opacityMs: AppMotion.entryRevealOpacity.inMilliseconds,
          slideMs: AppMotion.entryRevealSlide.inMilliseconds,
          child: destination,
        ),
      ),
      builder: (_, Widget? staggeredDestination) {
        final double ms = _ctrl.value * totalMs;

        // Fase 1: Brand Stamp (0–1050ms)
        final double stampOp = AppMotion.easeSmooth.transform(
          (ms / 800.0).clamp(0.0, 1.0),
        );
        final double stampMove = AppMotion.easeSmooth.transform(
          (ms / 1050.0).clamp(0.0, 1.0),
        );

        // Fase 2: Exit lockup naik (1050–2200ms), fade 1050–1850ms
        final double exitOpT = AppMotion.easeSmooth.transform(
          ((ms - 1050.0) / 800.0).clamp(0.0, 1.0),
        );
        final double exitMoveT = AppMotion.easePageFlow.transform(
          ((ms - 1050.0) / 1150.0).clamp(0.0, 1.0),
        );
        final double taglineT = ((ms - 1050.0) / 400.0).clamp(0.0, 1.0);

        final double heroOpacity =
            (stampOp * (1.0 - exitOpT)).clamp(0.0, 1.0);
        final double heroScale =
            (0.90 + 0.10 * stampMove) * (1.0 - 0.10 * exitMoveT);
        final double heroDy = 26.0 * (1.0 - stampMove) - 106.0 * exitMoveT;

        // Fase 2: Full-Height Sheet Rise (1050–2400ms)
        final double riseT = AppMotion.easePageFlow.transform(
          ((ms - 1050.0) / 1350.0).clamp(0.0, 1.0),
        );

        // Fase 2b: Meratakan radius & border atas (2400–2850ms)
        final double flattenT = Curves.easeOut.transform(
          ((ms - 2400.0) / 450.0).clamp(0.0, 1.0),
        );
        final double sheetRadius = AppSizes.radiusSheet * (1.0 - flattenT);
        final double sheetBorder = AppSizes.borderSheet * (1.0 - flattenT);

        final SystemUiOverlayStyle overlayStyle = ms >= 1300
            ? SystemUiOverlayStyle.dark
            : SystemUiOverlayStyle.light;

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: overlayStyle,
          child: Stack(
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
                    horizontal: AppSizes.spaceXl,
                  ),
                  child: Opacity(
                    opacity: heroOpacity,
                    child: Transform.translate(
                      offset: Offset(0, heroDy),
                      child: Transform.scale(
                        scale: heroScale,
                        child: NeoSplashBrandLockup(
                          taglineOpacity: 1.0 - taglineT,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              FractionalTranslation(
                translation: Offset(0.0, 1.02 * (1.0 - riseT)),
                child: NeoSheetSurface(
                  topRadius: sheetRadius,
                  borderWidth: sheetBorder,
                  child: staggeredDestination!,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
