import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

import '../../core/app_colors.dart';
import '../../core/app_motion.dart';
import '../../core/app_sizes.dart';
import '../../core/app_text_styles.dart';

/// Tombol aksi Neo-Brutalism dengan *mechanical press* + *interruptible spring
/// release*, fokus aksesibel, target sentuh >= 48dp, dan state disabled jelas.
class NeoButton extends StatefulWidget {
  const NeoButton({
    super.key,
    required this.label,
    this.onPressed,
    this.color = AppColors.accentYellow,
    this.foregroundColor = AppColors.ink,
    this.icon,
    this.iconSize = 18,
    this.expand = false,
    this.compact = false,
    this.textStyle,
    this.shadowOffset,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final Color foregroundColor;
  final IconData? icon;
  final double iconSize;
  final bool expand;
  final bool compact;
  final TextStyle? textStyle;
  final Offset? shadowOffset;

  bool get isEnabled => onPressed != null;

  @override
  State<NeoButton> createState() => _NeoButtonState();
}

class _NeoButtonState extends State<NeoButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pressCtrl;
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
  }

  void _onPressStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed &&
        !_pressed &&
        _pressCtrl.value != 0.0) {
      _pressCtrl.value = 0.0;
    }
  }

  @override
  void didUpdateWidget(covariant NeoButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.isEnabled && (_pressed || _pressCtrl.value != 0.0)) {
      _pressed = false;
      _pressCtrl.value = 0.0;
    }
  }

  @override
  void dispose() {
    _pressCtrl
      ..removeStatusListener(_onPressStatus)
      ..dispose();
    super.dispose();
  }

  void _setPressed(bool value) {
    if (!widget.isEnabled || _pressed == value) return;
    _pressed = value;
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
    HapticFeedback.mediumImpact();
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final bool enabled = widget.isEnabled;
    final bool darkFill = widget.color == AppColors.ink;
    final Offset restOffset = widget.shadowOffset ?? AppSizes.shadowOffset;
    final BorderRadius borderRadius = AppSizes.radius(AppSizes.radiusCard);
    final TextStyle resolvedTextStyle =
        (widget.textStyle ?? AppTextStyles.labelStrong).copyWith(
      color: widget.foregroundColor,
    );

    final Widget content = Row(
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        if (widget.icon != null) ...<Widget>[
          ExcludeSemantics(
            child: Icon(
              widget.icon,
              size: widget.iconSize,
              color: widget.foregroundColor,
            ),
          ),
          const SizedBox(width: AppSizes.spaceSm),
        ],
        Flexible(
          child: Text(
            widget.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: resolvedTextStyle,
          ),
        ),
      ],
    );

    final Widget surfaceChild = Material(
      type: MaterialType.transparency,
      borderRadius: borderRadius,
      clipBehavior: enabled ? Clip.antiAlias : Clip.none,
      child: InkWell(
        borderRadius: borderRadius,
        focusColor: darkFill
            ? AppColors.surface.withValues(alpha: 0.24)
            : AppColors.ink.withValues(alpha: 0.12),
        overlayColor: darkFill
            ? WidgetStatePropertyAll<Color>(
                AppColors.surface.withValues(alpha: 0.14),
              )
            : null,
        onTap: enabled ? _handleTap : null,
        onHighlightChanged: enabled ? _setPressed : null,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: widget.compact ? 48 : 50),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal:
                  widget.compact ? AppSizes.spaceLg : AppSizes.spaceXl,
              vertical: widget.compact ? AppSizes.spaceSm : AppSizes.spaceMd,
            ),
            child: Opacity(opacity: enabled ? 1.0 : 0.48, child: content),
          ),
        ),
      ),
    );

    return Semantics(
      button: true,
      enabled: enabled,
      excludeSemantics: true,
      label: widget.label,
      child: AnimatedBuilder(
        animation: _pressCtrl,
        child: surfaceChild,
        builder: (_, Widget? child) {
          final double t = enabled ? _pressCtrl.value.clamp(-0.14, 1.0) : 0.0;
          final double shadowFactor = (1.0 - t).clamp(0.0, 1.14);
          final List<BoxShadow>? boxShadow;
          if (!enabled || t >= 0.95) {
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
          return SizedBox(
            width: widget.expand ? double.infinity : null,
            child: Transform.translate(
              offset: Offset(restOffset.dx * t, restOffset.dy * t),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: enabled ? widget.color : AppColors.surfaceWarm,
                  borderRadius: borderRadius,
                  border: Border.all(
                    color: AppColors.ink,
                    width: AppSizes.borderThick,
                  ),
                  boxShadow: boxShadow,
                ),
                child: child,
              ),
            ),
          );
        },
      ),
    );
  }
}
