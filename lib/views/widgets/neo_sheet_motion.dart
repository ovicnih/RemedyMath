import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/app_motion.dart';
import '../../core/app_sizes.dart';
import '../../core/app_text_styles.dart';
import 'brand.dart';
import 'eyebrow_label.dart';

/// Painter outline 3-sisi (kiri, atas membulat, kanan) untuk *rising sheet*
/// Neo-Brutalist agar tetap aman saat radius & ketebalan menganimasikan
/// transisi menuju layar penuh tanpa asersi non-uniform `Border`.
class NeoSheetEdgePainter extends CustomPainter {
  const NeoSheetEdgePainter({
    required this.radius,
    required this.borderWidth,
  });

  final double radius;
  final double borderWidth;

  static final Paint _edgePaint = Paint()
    ..color = AppColors.ink
    ..style = PaintingStyle.stroke
    ..isAntiAlias = true;

  @override
  void paint(Canvas canvas, Size size) {
    if (borderWidth <= 0.01 || size.width <= 0 || size.height <= 0) return;

    final double half = borderWidth / 2.0;
    final double maxRadius = math.min(size.width / 2.0, size.height);
    final double clampedOuterR = radius.clamp(0.0, maxRadius);
    final double innerR = math.max(0.0, clampedOuterR - half);

    final Path path = Path()..moveTo(half, size.height);
    path.lineTo(half, half + innerR);
    if (innerR > 0.01) {
      path.arcToPoint(
        Offset(half + innerR, half),
        radius: Radius.circular(innerR),
        clockwise: true,
      );
    }
    path.lineTo(size.width - half - innerR, half);
    if (innerR > 0.01) {
      path.arcToPoint(
        Offset(size.width - half, half + innerR),
        radius: Radius.circular(innerR),
        clockwise: true,
      );
    }
    path.lineTo(size.width - half, size.height);

    _edgePaint.strokeWidth = borderWidth;
    canvas.drawPath(path, _edgePaint);
  }

  @override
  bool shouldRepaint(covariant NeoSheetEdgePainter oldDelegate) =>
      oldDelegate.radius != radius || oldDelegate.borderWidth != borderWidth;
}

/// Pembungkus permukaan sheet krem `#FFFDF5` ber-sudut atas [topRadius] dan
/// outline ink [borderWidth]. Saat keduanya ~0, mengembalikan [child] langsung.
class NeoSheetSurface extends StatelessWidget {
  const NeoSheetSurface({
    super.key,
    required this.child,
    this.topRadius = AppSizes.radiusSheet,
    this.borderWidth = AppSizes.borderSheet,
    this.backgroundColor = AppColors.background,
  });

  final Widget child;
  final double topRadius;
  final double borderWidth;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    final bool hasRadius = topRadius > 0.01;
    final bool hasBorder = borderWidth > 0.01;

    // Pertahankan kedalaman pohon widget konstan (tanpa conditional wrapper)
    // supaya State layar di dalam [child] tidak pernah di-remount saat transisi
    // mendarat di frame akhir.
    return CustomPaint(
      foregroundPainter: hasBorder
          ? NeoSheetEdgePainter(
              radius: topRadius,
              borderWidth: borderWidth,
            )
          : null,
      child: ClipRRect(
        clipBehavior: hasRadius ? Clip.antiAlias : Clip.none,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(hasRadius ? topRadius : 0.0),
        ),
        child: ColoredBox(
          color: backgroundColor,
          child: child,
        ),
      ),
    );
  }
}

/// Pegangan atas tipis `#141414` (`44×5dp`) untuk sheet Auth Gate.
class NeoSheetGripBar extends StatelessWidget {
  const NeoSheetGripBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 5,
      decoration: BoxDecoration(
        color: AppColors.ink.withValues(alpha: 0.9),
        borderRadius: AppSizes.radius(AppSizes.radiusPill),
      ),
    );
  }
}

/// Garis grid matematika halus `28dp` di latar Ink `#141414` splash screen.
class MathGridPainter extends CustomPainter {
  const MathGridPainter({this.step = 28.0});

  final double step;

  static final Paint _gridPaint = Paint()
    ..color = AppColors.background.withValues(alpha: 0.06)
    ..strokeWidth = 1.0
    ..style = PaintingStyle.stroke;

  @override
  void paint(Canvas canvas, Size size) {
    if (step <= 0) return;
    for (double x = 0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), _gridPaint);
    }
    for (double y = 0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), _gridPaint);
    }
  }

  @override
  bool shouldRepaint(covariant MathGridPainter oldDelegate) =>
      oldDelegate.step != step;
}

/// Lockup brand di atas latar Ink `#141414`: `AppLogo(64)` + pill + wordmark
/// + tagline opsional yang memudar saat lockup meluncur ke strip header atas.
class NeoSplashBrandLockup extends StatelessWidget {
  const NeoSplashBrandLockup({
    super.key,
    this.taglineOpacity = 1.0,
    this.logoSize = 64.0,
  });

  final double taglineOpacity;
  final double logoSize;

  @override
  Widget build(BuildContext context) {
    final double clampedTagline = taglineOpacity.clamp(0.0, 1.0);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              AppLogo(size: logoSize),
              const SizedBox(width: AppSizes.spaceMd + 2),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const EyebrowLabel(
                    label: 'DIAGNOSTIK & REMEDIAL IRT',
                    color: AppColors.surfaceWarm,
                  ),
                  const SizedBox(height: 5),
                  Text.rich(
                    TextSpan(
                      text: AppLogo.brandName,
                      children: <InlineSpan>[
                        TextSpan(
                          text: '.',
                          style: AppTextStyles.displayLg.copyWith(
                            fontSize: 24,
                            height: 1.05,
                            letterSpacing: -0.6,
                            color: AppColors.accentPink,
                          ),
                        ),
                      ],
                    ),
                    maxLines: 1,
                    style: AppTextStyles.displayLg.copyWith(
                      fontSize: 24,
                      height: 1.05,
                      letterSpacing: -0.6,
                      color: AppColors.background,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: AppSizes.spaceSm),
          child: Opacity(
            opacity: clampedTagline,
            child: Text(
              'Kalibrasi prasyarat aljabar adaptif',
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodyMd.copyWith(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.background.withValues(alpha: 0.78),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Ruang lingkup progres stagger global untuk Fase 3 *Entry Motion* Varian A.
class NeoEntryStaggerScope extends InheritedWidget {
  const NeoEntryStaggerScope({
    super.key,
    required this.progress,
    required this.totalMs,
    required this.startMs,
    required this.stepMs,
    required this.opacityMs,
    required this.slideMs,
    required super.child,
  });

  final Animation<double> progress;
  final int totalMs;
  final int startMs;
  final int stepMs;
  final int opacityMs;
  final int slideMs;

  static NeoEntryStaggerScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<NeoEntryStaggerScope>();

  @override
  bool updateShouldNotify(covariant NeoEntryStaggerScope oldWidget) =>
      oldWidget.progress != progress ||
      oldWidget.totalMs != totalMs ||
      oldWidget.startMs != startMs ||
      oldWidget.stepMs != stepMs ||
      oldWidget.opacityMs != opacityMs ||
      oldWidget.slideMs != slideMs;
}

/// Elemen konten yang masuk dengan stagger [NeoEntryStaggerScope] saat splash
/// berlangsung memakai `FadeTransition` GPU-composited (bebas `Opacity` saveLayer).
/// Di luar scope atau saat *reduced motion*, merender [child] apa adanya.
class NeoEntryStaggerItem extends StatefulWidget {
  const NeoEntryStaggerItem({
    super.key,
    required this.index,
    required this.child,
    this.slideY = 16.0,
  });

  final int index;
  final Widget child;
  final double slideY;

  @override
  State<NeoEntryStaggerItem> createState() => _NeoEntryStaggerItemState();
}

class _NeoEntryStaggerItemState extends State<NeoEntryStaggerItem> {
  NeoEntryStaggerScope? _scope;
  CurvedAnimation? _opacityAnim;
  CurvedAnimation? _slideAnim;

  void _disposeAnims() {
    _opacityAnim?.dispose();
    _opacityAnim = null;
    _slideAnim?.dispose();
    _slideAnim = null;
  }

  void _rebuildAnims(NeoEntryStaggerScope? nextScope) {
    _disposeAnims();
    _scope = nextScope;
    if (nextScope == null || nextScope.totalMs <= 0) return;

    final int itemStart = nextScope.startMs + widget.index * nextScope.stepMs;
    final double opBegin = (itemStart / nextScope.totalMs).clamp(0.0, 1.0);
    final double opEnd =
        ((itemStart + nextScope.opacityMs) / nextScope.totalMs).clamp(opBegin, 1.0);
    final double slBegin = opBegin;
    final double slEnd =
        ((itemStart + nextScope.slideMs) / nextScope.totalMs).clamp(slBegin, 1.0);

    _opacityAnim = CurvedAnimation(
      parent: nextScope.progress,
      curve: Interval(opBegin, opEnd, curve: AppMotion.easeSmooth),
    );
    _slideAnim = CurvedAnimation(
      parent: nextScope.progress,
      curve: Interval(slBegin, slEnd, curve: AppMotion.easePageFlow),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final NeoEntryStaggerScope? next = NeoEntryStaggerScope.maybeOf(context);
    if (next?.progress != _scope?.progress ||
        next?.totalMs != _scope?.totalMs ||
        next?.startMs != _scope?.startMs ||
        next?.stepMs != _scope?.stepMs) {
      _rebuildAnims(next);
    }
  }

  @override
  void didUpdateWidget(covariant NeoEntryStaggerItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index) {
      _rebuildAnims(_scope);
    }
  }

  @override
  void dispose() {
    _disposeAnims();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_opacityAnim == null ||
        _slideAnim == null ||
        AppMotion.isReduced(context)) {
      return widget.child;
    }

    return FadeTransition(
      opacity: _opacityAnim!,
      child: AnimatedBuilder(
        animation: _slideAnim!,
        child: RepaintBoundary(child: widget.child),
        builder: (_, Widget? builtChild) {
          final double dy = widget.slideY * (1.0 - _slideAnim!.value);
          return Transform.translate(
            offset: Offset(0, dy),
            child: builtChild,
          );
        },
      ),
    );
  }
}
