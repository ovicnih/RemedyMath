import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_colors.dart';
import '../../core/app_motion.dart';
import '../../core/app_sizes.dart';
import '../../core/app_text_styles.dart';

/// Floating Dark-Ink Pill Navigation Dock dengan sliding yellow pill indicator.
class AppBottomNav extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final BorderRadius dockRadius = AppSizes.radius(AppSizes.radiusPill);
    final int count = destinations.isEmpty ? 1 : destinations.length;
    final int safeIndex = currentIndex.clamp(0, count - 1);
    final double alignX = count <= 1 ? 0.0 : -1.0 + 2.0 * safeIndex / (count - 1);
    final Duration switchDuration = AppMotion.of(context, AppMotion.tabSwitch);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.spaceLg,
          AppSizes.spaceXs,
          AppSizes.spaceLg,
          AppSizes.spaceMd,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.ink,
            borderRadius: dockRadius,
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.spaceXs + 2),
            child: Stack(
              children: <Widget>[
                if (destinations.isNotEmpty)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: AnimatedAlign(
                        alignment: AlignmentDirectional(alignX, 0.0),
                        duration: switchDuration,
                        curve: AppMotion.easeOut,
                        child: FractionallySizedBox(
                          widthFactor: 1.0 / count,
                          heightFactor: 1.0,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: DecoratedBox(
                              key: const ValueKey<String>('nav_active_pill'),
                              decoration: BoxDecoration(
                                color: AppColors.accentYellow,
                                borderRadius: dockRadius,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                Row(
                  children: <Widget>[
                    for (int i = 0; i < destinations.length; i++)
                      Expanded(
                        child: _NavPill(
                          item: destinations[i],
                          selected: i == safeIndex,
                          duration: switchDuration,
                          onTap: () {
                            if (i != safeIndex) {
                              HapticFeedback.selectionClick();
                            }
                            onSelect(i);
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
    required this.item,
    required this.selected,
    required this.duration,
    required this.onTap,
  });

  final AppBottomNavItem item;
  final bool selected;
  final Duration duration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color foreground = selected
        ? AppColors.ink
        : AppColors.background.withValues(alpha: 0.88);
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
                child: TweenAnimationBuilder<Color?>(
                  tween: ColorTween(end: foreground),
                  duration: duration,
                  curve: AppMotion.easeOut,
                  builder: (_, Color? animatedColor, __) {
                    final Color tone = animatedColor ?? foreground;
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        AnimatedScale(
                          scale: selected ? 1.08 : 1.0,
                          duration: duration,
                          curve: AppMotion.easeOut,
                          child: Icon(
                            selected ? item.selectedIcon : item.icon,
                            size: 20,
                            color: tone,
                          ),
                        ),
                        const SizedBox(height: 2),
                        AnimatedDefaultTextStyle(
                          duration: duration,
                          curve: AppMotion.easeOut,
                          style: AppTextStyles.caption.copyWith(
                            color: tone,
                            fontWeight:
                                selected ? FontWeight.w900 : FontWeight.w700,
                          ),
                          child: Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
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
