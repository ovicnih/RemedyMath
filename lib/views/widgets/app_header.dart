import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../controllers/app_controller.dart';
import '../../core/app_colors.dart';
import '../../core/app_motion.dart';
import '../../core/app_sizes.dart';
import '../../core/app_text_styles.dart';
import '../../core/neo_page_route.dart';
import '../../views/pages/settings_page.dart';
import 'brand.dart';

/// Header beranda mengambang bergaya Neo-Brutalism Pill (selaras dengan
/// floating bottom dock [AppBottomNav]).
class AppHeader extends StatelessWidget {
  const AppHeader({super.key, this.showBorder = false});

  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    final String kelas = context.select<AppController, String>(
      (AppController c) => c.profile?.className ?? 'SMA Kelas 10',
    );
    final String? photoPath = context.select<AppController, String?>(
      (AppController c) => c.profile?.photoPath,
    );

    return ColoredBox(
      color: AppColors.background,
      child: SafeArea(
        bottom: false,
        child: NeoTopBar(
          subtitle: 'Beranda',
          className: kelas,
          photoPath: photoPath,
          elevated: showBorder,
          showBack: false,
        ),
      ),
    );
  }
}

/// Top bar mengambang Neo-Brutalism: kapsul putih ber-border tebal `#141414`
/// dengan bayangan tegas, tombol back stempel kuning, lencana konteks halaman,
/// dan klaster profil kanan.
class NeoTopBar extends StatelessWidget {
  const NeoTopBar({
    super.key,
    required this.subtitle,
    required this.className,
    required this.photoPath,
    this.showBack = false,
    this.elevated = false,
    this.profileLocked = false,
    this.disableProfileTap = false,
  });

  final String subtitle;
  final String className;
  final String? photoPath;
  final bool showBack;
  final bool elevated;
  final bool profileLocked;
  final bool disableProfileTap;

  static const double _badgeMaxWidth = 128;

  Color _contextTone(String label) {
    final String lower = label.trim().toLowerCase();
    if (lower.contains('diagnostik') || lower.contains('hasil')) {
      return AppColors.accentViolet;
    }
    if (lower.contains('remedial') || lower.contains('materi')) {
      return AppColors.accentGreen;
    }
    if (lower.contains('progres')) {
      return AppColors.accentBlue;
    }
    if (lower.contains('pengaturan')) {
      return AppColors.accentPink;
    }
    if (lower.contains('post-test') ||
        lower.contains('pembahasan') ||
        lower.contains('sesuaikan')) {
      return AppColors.accentPeach;
    }
    return AppColors.accentYellow;
  }

  @override
  Widget build(BuildContext context) {
    final BorderRadius shellRadius = AppSizes.radius(AppSizes.radiusCard);
    final String cleanSubtitle =
        subtitle.trim().isEmpty ? 'Beranda' : subtitle.trim();
    final Color badgeTone = _contextTone(cleanSubtitle);

    return DefaultTextStyle(
      style: AppTextStyles.bodyMd,
      child: Align(
        alignment: Alignment.center,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.spaceLg,
              AppSizes.spaceXs + 2,
              AppSizes.spaceLg,
              AppSizes.spaceXs + 2,
            ),
            child: AnimatedContainer(
              duration: AppMotion.of(context, AppMotion.pressUp),
              curve: AppMotion.easeOut,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.spaceSm,
                vertical: AppSizes.spaceXs + 2,
              ),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: shellRadius,
                border: Border.all(
                  color: AppColors.ink,
                  width: AppSizes.borderThick,
                ),
                boxShadow: elevated ? AppSizes.shadowCard : AppSizes.shadowSmall,
              ),
              child: Row(
                children: <Widget>[
                  if (showBack)
                    _BackStampButton(
                      onTap: () => Navigator.of(context).maybePop(),
                    )
                  else
                    const ExcludeSemantics(
                      child: Padding(
                        padding: EdgeInsets.only(left: 2),
                        child: AppLogo(size: 36),
                      ),
                    ),
                  const SizedBox(width: AppSizes.spaceSm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: _Wordmark(),
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: _ContextMicroTag(
                            label: cleanSubtitle,
                            color: badgeTone,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSizes.spaceXs),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: _badgeMaxWidth),
                    child: ClassBadge(label: className),
                  ),
                  const SizedBox(width: AppSizes.spaceXs),
                  ProfileAvatar(
                    size: 36,
                    photoPath: photoPath,
                    heroTag: (!disableProfileTap && !profileLocked && !showBack)
                        ? ProfileAvatar.heroTagProfile
                        : null,
                    semanticLabel: disableProfileTap
                        ? 'Foto profil'
                        : (profileLocked
                            ? 'Profil terkunci saat kuis'
                            : 'Buka pengaturan profil'),
                    onTap: disableProfileTap
                        ? null
                        : (profileLocked
                            ? () => ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Profil tidak dapat diakses selama kuis berlangsung. '
                                      'Selesaikan kuis terlebih dahulu.',
                                    ),
                                  ),
                                )
                            : () => Navigator.of(context).push(
                                  NeoPageRoute<void>(
                                    builder: (_) => const SettingsPage(),
                                  ),
                                )),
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

class _BackStampButton extends StatefulWidget {
  const _BackStampButton({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_BackStampButton> createState() => _BackStampButtonState();
}

class _BackStampButtonState extends State<_BackStampButton>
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
  void dispose() {
    _pressCtrl
      ..removeStatusListener(_onPressStatus)
      ..dispose();
    super.dispose();
  }

  void _setPressed(bool value) {
    if (_pressed == value) return;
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

  @override
  Widget build(BuildContext context) {
    final BorderRadius hitRadius = AppSizes.radius(AppSizes.radiusChip + 4);
    final BorderRadius radius = AppSizes.radius(AppSizes.radiusChip);
    const Offset restOffset = AppSizes.shadowSmallOffset;

    final Widget stampBox = AnimatedBuilder(
      animation: _pressCtrl,
      child: const Center(
        child: Icon(
          Icons.arrow_back_rounded,
          size: 20,
          color: AppColors.ink,
        ),
      ),
      builder: (_, Widget? child) {
        final double t = _pressCtrl.value.clamp(-0.14, 1.0);
        final double shadowFactor = (1.0 - t).clamp(0.0, 1.14);
        final List<BoxShadow>? shadow = t >= 0.95
            ? null
            : AppSizes.shadow(
                offset: Offset(
                  restOffset.dx * shadowFactor,
                  restOffset.dy * shadowFactor,
                ),
              );
        return Transform.translate(
          offset: Offset(restOffset.dx * t, restOffset.dy * t),
          child: SizedBox(
            width: 36,
            height: 36,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.accentYellow,
                borderRadius: radius,
                border: Border.all(
                  color: AppColors.ink,
                  width: AppSizes.borderThin,
                ),
                boxShadow: shadow,
              ),
              child: child,
            ),
          ),
        );
      },
    );

    return Semantics(
      button: true,
      excludeSemantics: true,
      label: 'Kembali',
      child: RepaintBoundary(
        child: Material(
          type: MaterialType.transparency,
          borderRadius: hitRadius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            borderRadius: hitRadius,
            onHighlightChanged: _setPressed,
            onTap: () {
              HapticFeedback.selectionClick();
              widget.onTap();
            },
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 44, minHeight: 48),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: stampBox,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ContextMicroTag extends StatelessWidget {
  const _ContextMicroTag({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: AppSizes.radius(AppSizes.radiusPill),
        border: Border.all(
          color: AppColors.ink,
          width: AppSizes.borderHairline,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Text(
          label.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.caption.copyWith(
            fontSize: 10,
            height: 1.15,
            letterSpacing: 0.4,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark();

  @override
  Widget build(BuildContext context) {
    final TextStyle style = AppTextStyles.titleMd.copyWith(letterSpacing: -0.2);
    return Text.rich(
      TextSpan(
        text: AppLogo.brandName,
        children: <InlineSpan>[
          TextSpan(
            text: '.',
            style: style.copyWith(color: AppColors.accentPink),
          ),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
  }
}

/// Sticker badge kelas ringkas di atas kanvas / top pill.
class ClassBadge extends StatelessWidget {
  const ClassBadge({super.key, this.label});

  final String? label;

  @override
  Widget build(BuildContext context) {
    final String resolved = label ??
        context.select<AppController, String>(
          (AppController c) => c.profile?.className ?? 'SMA Kelas 10',
        );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: AppSizes.radius(AppSizes.radiusPill),
        border: Border.all(color: AppColors.ink, width: AppSizes.borderThin),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.spaceSm,
          vertical: 4,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ExcludeSemantics(
              child: Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: AppColors.accentGreen,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.ink,
                    width: AppSizes.borderHairline,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                resolved,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption.copyWith(
                  letterSpacing: 0,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
