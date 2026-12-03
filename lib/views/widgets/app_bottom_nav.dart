import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

import '../../core/app_colors.dart';
import '../../core/app_motion.dart';
import '../../core/app_sizes.dart';
import '../../core/app_text_styles.dart';

/// Floating Dark-Ink Pill Navigation Dock dengan sliding yellow pill berbasis
/// [SpringSimulation], *velocity micro-stretch*, dan *pop-settle* ikon aktif.
class AppBottomNav extends StatefulWidget {
  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onSelect,
    required this.destinations,
  });

  final int currentIndex;
  final ValueChanged<int> onSelect;
  final List<AppBottomNavItem> destinations;

  @override
  State<AppBottomNav> createState() => _AppBottomNavState();
}

class _AppBottomNavState extends State<AppBottomNav>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pillCtrl;

  int get _safeIndex {
    final int count =
        widget.destinations.isEmpty ? 1 : widget.destinations.length;
    return widget.currentIndex.clamp(0, count - 1);
  }

  @override
  void initState() {
    super.initState();
    _pillCtrl = AnimationController.unbounded(
      vsync: this,
      value: _safeIndex.toDouble(),
    )..addStatusListener(_onPillStatus);
  }

  void _onPillStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      final double target = _safeIndex.toDouble();
      if (_pillCtrl.value != target) {
        _pillCtrl.value = target;
      }
    }
  }

  @override
  void didUpdateWidget(covariant AppBottomNav oldWidget) {
    super.didUpdateWidget(oldWidget);
    final int nextIndex = _safeIndex;
    final int oldCount =
        oldWidget.destinations.isEmpty ? 1 : oldWidget.destinations.length;
    final int prevIndex = oldWidget.currentIndex.clamp(0, oldCount - 1);

    if (nextIndex != prevIndex) {
      if (AppMotion.isReduced(context)) {
        _pillCtrl.value = nextIndex.toDouble();
      } else {
        _pillCtrl.animateWith(
          SpringSimulation(
            AppMotion.spatialDock,
            _pillCtrl.value,
            nextIndex.toDouble(),
            _pillCtrl.velocity,
          ),
        );
      }
    } else if (_pillCtrl.value != nextIndex.toDouble() &&
        !_pillCtrl.isAnimating) {
      _pillCtrl.value = nextIndex.toDouble();
    }
  }

  @override
  void dispose() {
    _pillCtrl
      ..removeStatusListener(_onPillStatus)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final BorderRadius dockRadius = AppSizes.radius(AppSizes.radiusPill);
    final int count =
        widget.destinations.isEmpty ? 1 : widget.destinations.length;
    final int safeIndex = _safeIndex;
    final bool reduced = AppMotion.isReduced(context);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.spaceLg,
          AppSizes.spaceXs,
          AppSizes.spaceLg,
          AppSizes.spaceMd,
        ),
        child: RepaintBoundary(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.ink,
              borderRadius: dockRadius,
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.spaceXs + 2),
              child: Stack(
                children: <Widget>[
                  if (widget.destinations.isNotEmpty)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: FractionallySizedBox(
                            widthFactor: 1.0 / count,
                            heightFactor: 1.0,
                            child: AnimatedBuilder(
                              animation: _pillCtrl,
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 2),
                                child: DecoratedBox(
                                  key: const ValueKey<String>('nav_active_pill'),
                                  decoration: BoxDecoration(
                                    color: AppColors.accentYellow,
                                    borderRadius: dockRadius,
                                  ),
                                ),
                              ),
                              builder: (_, Widget? pillChild) {
                                final double pos = reduced
                                    ? safeIndex.toDouble()
                                    : _pillCtrl.value;
                                final double stretch = reduced
                                    ? 1.0
                                    : (1.0 + _pillCtrl.velocity.abs() * 0.015)
                                        .clamp(1.0, 1.12);
                                return FractionalTranslation(
                                  translation: Offset(pos, 0.0),
                                  child: Transform.scale(
                                    scaleX: stretch,
                                    scaleY: 1.0,
                                    alignment: Alignment.center,
                                    child: pillChild,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  Row(
                    children: <Widget>[
                      for (int i = 0; i < widget.destinations.length; i++)
                        Expanded(
                          child: _NavPill(
                            index: i,
                            item: widget.destinations[i],
                            selected: i == safeIndex,
                            reduced: reduced,
                            pillPosition: _pillCtrl,
                            onTap: () {
                              if (i != safeIndex) {
                                HapticFeedback.selectionClick();
                              }
                              widget.onSelect(i);
                            },
                          ),
                        ),
                    ],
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

class AppBottomNavItem {
  const AppBottomNavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

class _NavPill extends StatelessWidget {
  const _NavPill({
    required this.index,
    required this.item,
    required this.selected,
    required this.reduced,
    required this.pillPosition,
    required this.onTap,
  });

  final int index;
  final AppBottomNavItem item;
  final bool selected;
  final bool reduced;
  final Animation<double> pillPosition;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color unselectedColor = AppColors.background.withValues(alpha: 0.88);
    final BorderRadius pillRadius = AppSizes.radius(AppSizes.radiusPill);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Semantics(
        button: true,
        selected: selected,
        excludeSemantics: true,
        label: item.label,
        child: Material(
          type: MaterialType.transparency,
          borderRadius: pillRadius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            borderRadius: pillRadius,
            focusColor: AppColors.surface.withValues(alpha: 0.24),
            overlayColor: WidgetStatePropertyAll<Color>(
              AppColors.surface.withValues(alpha: 0.14),
            ),
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.spaceXs,
                  vertical: AppSizes.spaceSm,
                ),
                child: AnimatedBuilder(
                  animation: pillPosition,
                  builder: (_, __) {
                    final double t = reduced
                        ? (selected ? 1.0 : 0.0)
                        : (1.0 - (pillPosition.value - index).abs())
                            .clamp(0.0, 1.0);
                    final Color tone =
                        Color.lerp(unselectedColor, AppColors.ink, t) ??
                            unselectedColor;
                    final double pop = reduced
                        ? (selected ? 1.06 : 1.0)
                        : (1.0 + 0.06 * t + 0.08 * math.sin(math.pi * t * t));
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Transform.scale(
                          scale: pop,
                          child: Icon(
                            selected ? item.selectedIcon : item.icon,
                            size: 20,
                            color: tone,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.caption.copyWith(
                            color: tone,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
