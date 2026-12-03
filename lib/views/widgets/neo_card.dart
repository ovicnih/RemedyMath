import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

import '../../core/app_colors.dart';
import '../../core/app_motion.dart';
import '../../core/app_sizes.dart';

/// Kartu dasar Neo-Brutalism × Bento: border tegas, bayangan tajam,
/// semantik kontrol aksesibel, transisi warna halus, dan *mechanical press*
/// dengan *interruptible spring release* saat interaktif.
class NeoCard extends StatefulWidget {
  const NeoCard({
    super.key,
    required this.child,
    this.color = AppColors.surface,
    this.padding = const EdgeInsets.all(AppSizes.spaceLg),
    this.onTap,
    this.borderColor = AppColors.ink,
    this.borderWidth = AppSizes.borderThick,
    this.elevated = true,
    this.radius,
    this.shadowOffset,
    this.semanticLabel,
    this.hapticOnHighlight = false,
  });

  final Widget child;
  final Color color;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color borderColor;
  final double borderWidth;
  final bool elevated;
  final double? radius;
  final Offset? shadowOffset;
  final String? semanticLabel;
  final bool hapticOnHighlight;

  static Border borderFor(
    Color color, {
    double width = AppSizes.borderThick,
  }) =>
      Border.all(
        color: color,
        width: width,
      );

  @override
  State<NeoCard> createState() => _NeoCardState();
}

class _NeoCardState extends State<NeoCard> with TickerProviderStateMixin {
  late final AnimationController _pressCtrl;
  late final AnimationController _colorCtrl;
  late final Listenable _mergedAnimations;
  late Color _fromColor;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _pressCtrl = AnimationController(
      vsync: this,
      value: 0.0,
      lowerBound: -0.2,
      upperBound: 1.2,
    )..addStatusListener(_onPressStatus);
    _fromColor = widget.color;
    _colorCtrl = AnimationController(
      vsync: this,
      value: 1.0,
      duration: AppMotion.optionSelect,
    );
    _mergedAnimations = Listenable.merge(<Listenable>[_pressCtrl, _colorCtrl]);
  }

  void _onPressStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed &&
        !_pressed &&
        _pressCtrl.value != 0.0) {
      _pressCtrl.value = 0.0;
    }
  }

  @override
  void didUpdateWidget(covariant NeoCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final bool canPressNow = widget.onTap != null && widget.elevated;
    if (!canPressNow && (_pressed || _pressCtrl.value != 0.0)) {
      _pressed = false;
      _pressCtrl.value = 0.0;
    }
    if (oldWidget.color != widget.color) {
      _fromColor =
          Color.lerp(_fromColor, oldWidget.color, _colorCtrl.value) ??
              oldWidget.color;
      if (AppMotion.isReduced(context)) {
        _colorCtrl.value = 1.0;
      } else {
        _colorCtrl
          ..value = 0.0
          ..animateTo(
            1.0,
            duration: AppMotion.optionSelect,
            curve: AppMotion.easeOut,
          );
      }
    }
  }

  @override
  void dispose() {
    _pressCtrl
      ..removeStatusListener(_onPressStatus)
      ..dispose();
    _colorCtrl.dispose();
    super.dispose();
  }

  void _handleHighlight(bool value) {
    if (widget.onTap == null || !widget.elevated || _pressed == value) return;
    _pressed = value;
    if (value && widget.hapticOnHighlight) HapticFeedback.lightImpact();
    if (AppMotion.isReduced(context)) {
      _pressCtrl.value = value ? 1.0 : 0.0;
      return;
    }
    if (value) {
      _pressCtrl.animateTo(
        1.0,
        duration: AppMotion.pressDown,
        curve: AppMotion.easeOut,
      );
    } else {
      _pressCtrl.animateWith(
        SpringSimulation(
          AppMotion.spatialTactile,
          _pressCtrl.value,
          0.0,
          _pressCtrl.velocity,
        ),
      );
    }
  }

  void _handleTap() {
    if (!widget.hapticOnHighlight) HapticFeedback.lightImpact();
    widget.onTap?.call();
  }

  Color get _resolvedColor =>
      Color.lerp(_fromColor, widget.color, _colorCtrl.value) ?? widget.color;

  @override
  Widget build(BuildContext context) {
    final BorderRadius borderRadius =
        AppSizes.radius(widget.radius ?? AppSizes.radiusCard);
    final bool interactive = widget.onTap != null;
    final bool canPressAnimate = interactive && widget.elevated;
    final Offset restOffset = widget.shadowOffset ?? AppSizes.shadowOffset;

    final Widget surfaceChild = Material(
      type: MaterialType.transparency,
      borderRadius: borderRadius,
      clipBehavior: interactive ? Clip.antiAlias : Clip.none,
      child: InkWell(
        borderRadius: borderRadius,
        onTap: interactive ? _handleTap : null,
        onHighlightChanged: canPressAnimate ? _handleHighlight : null,
        child: Padding(padding: widget.padding, child: widget.child),
      ),
    );

    if (!canPressAnimate) {
      return Semantics(
        button: interactive,
        label: widget.semanticLabel,
        child: AnimatedBuilder(
          animation: _colorCtrl,
          child: surfaceChild,
          builder: (_, Widget? child) => DecoratedBox(
            decoration: BoxDecoration(
              color: _resolvedColor,
              borderRadius: borderRadius,
              border: NeoCard.borderFor(
                widget.borderColor,
                width: widget.borderWidth,
              ),
              boxShadow: widget.elevated
                  ? (widget.shadowOffset == null
                      ? AppSizes.shadowCard
                      : AppSizes.shadow(offset: restOffset))
                  : null,
            ),
            child: child,
          ),
        ),
      );
    }

    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: AnimatedBuilder(
        animation: _mergedAnimations,
        child: surfaceChild,
        builder: (_, Widget? child) {
          final double t = _pressCtrl.value.clamp(-0.14, 1.0);
          final double shadowFactor = (1.0 - t).clamp(0.0, 1.14);
          final List<BoxShadow>? boxShadow;
          if (t >= 0.95) {
            boxShadow = null;
          } else if (t.abs() < 0.001 && widget.shadowOffset == null) {
            boxShadow = AppSizes.shadowCard;
          } else {
            boxShadow = AppSizes.shadow(
              offset: Offset(
                restOffset.dx * shadowFactor,
                restOffset.dy * shadowFactor,
              ),
            );
          }

          return Transform.translate(
            offset: Offset(restOffset.dx * t, restOffset.dy * t),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: _resolvedColor,
                borderRadius: borderRadius,
                border: NeoCard.borderFor(
                  widget.borderColor,
                  width: widget.borderWidth,
                ),
                boxShadow: boxShadow,
              ),
              child: child,
            ),
          );
        },
      ),
    );
  }
}
