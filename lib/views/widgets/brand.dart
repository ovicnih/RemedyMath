import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/app_controller.dart';
import '../../core/app_assets.dart';
import '../../core/app_colors.dart';
import '../../core/app_motion.dart';
import '../../core/app_sizes.dart';
import '../../core/app_text_styles.dart';
import 'app_header.dart';
import 'app_logo_painter.dart';

/// Logo aplikasi RemedyMath: kotak membulat lime `#E2F16D` dengan huruf `R`
/// + tanda `+` dan satu outline hitam tegas tanpa bayangan.
///
/// Secara default dirender langsung memakai [RemedyLogoPainter] (vektor native)
/// agar tajam di seluruh ukuran tanpa efek pecah maupun garis ganda.
/// Jika [logoPath] diisi path kustom (mis. di test fallback), widget memakai
/// `Image.asset` dengan `FilterQuality.high` dan fallback glif sigma (`Σ`).
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 40,
    this.bordered = true,
    this.shadowed = false,

    /// Path asset logo (default konstanta terpusat). Diisi path kosong
    /// atau tidak valid dari test untuk memicu fallback glyph sigma.
    this.logoPath = AppAssets.logo,
  });

  /// Nama aplikasi. Dipakai juga sebagai teks wordmark di `AppHeader`.
  ///
  /// Ejaan mengikuti nama folder dan paket, yaitu `RemedyMath`. Dokumen
  /// `1-Bahan/` menuliskan `RemediMath`; belum ada keputusan final.
  /// Lihat `DESIGN-AUDIT.md` §11.
  static const String brandName = 'RemedyMath';

  /// Sisi kotak. Default 40 sesuai desain.
  final double size;

  /// Outline hitam tegas langsung menempel pada tepi kotak logo. Default `true`.
  final bool bordered;

  /// Bayangan `Offset(3, 3)`. Default `false`.
  final bool shadowed;

  /// Path asset logo buatan pengguna (8R.5).
  final String logoPath;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(size * 0.22);
    final double outlineWidth =
        (size * 0.06).clamp(AppSizes.borderThick, 5.5).toDouble();
    final bool useVectorLogo = logoPath == AppAssets.logo;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: shadowed ? AppSizes.shadowLogoOffset : null,
      ),
      child: SizedBox(
        width: size,
        height: size,
        child: useVectorLogo
            ? CustomPaint(
                size: Size.square(size),
                painter: RemedyLogoPainter(
                  bordered: bordered,
                  strokeWidth: outlineWidth,
                ),
              )
            : ClipRRect(
                borderRadius: radius,
                child: Image.asset(
                  logoPath,
                  width: size,
                  height: size,
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.high,
                  isAntiAlias: true,
                  cacheWidth:
                      (size * MediaQuery.devicePixelRatioOf(context) * 2)
                          .round(),
                  errorBuilder: (_, __, ___) => Container(
                    width: size,
                    height: size,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.accentYellow,
                      borderRadius: radius,
                      border: bordered
                          ? Border.all(
                              color: AppColors.ink,
                              width: outlineWidth,
                            )
                          : null,
                    ),
                    child: Text(
                      'Σ',
                      style: AppTextStyles.mathDisplay.copyWith(
                        fontSize: size * 0.55,
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

/// Avatar lingkaran: bg `#FF69B4`, border 3 px, inisial profil.
///
/// Default diameter 36 sesuai desain. Inisial diambil dari
/// [AppController] supaya pemanggil tidak perlu mengirimnya; [initials]
/// bisa dipakai untuk override di preview atau test.
/// Mendukung [photoPath] untuk menampilkan foto profil dari galeri.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    this.initials,
    this.size = 36,
    this.photoPath,
    this.onTap,
    this.semanticLabel,
    this.heroTag,
  });

  /// Tag Hero bersama antara header dan kartu profil Pengaturan.
  static const Object heroTagProfile = 'remedy-profile-avatar';

  /// Inisial profil. Kalau `null`, dibaca dari [AppController].
  final String? initials;

  /// Diameter lingkaran. Default 36 sesuai desain.
  final double size;

  /// Path foto profil lokal (dari image_picker). Kalau null, dibaca dari
  /// [AppController.profile?.photoPath].
  final String? photoPath;

  /// Callback saat avatar diketuk (mis. buka halaman Pengaturan).
  final VoidCallback? onTap;

  /// Label aksesibilitas tombol avatar untuk screen reader.
  final String? semanticLabel;

  /// Tag Hero opsional untuk shared-element transition menuju Pengaturan.
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    final String resolved = initials ??
        context.select<AppController, String>(
          (AppController c) => c.profile?.initials ?? '?',
        );
    final String? resolvedPhoto = photoPath ??
        context.select<AppController, String?>(
          (AppController c) => c.profile?.photoPath,
        );
    // 8P.4: latar pink hanya untuk inisial. Saat foto ditampilkan, latar
    // harus transparan agar tidak tampak cincin pink di belakang foto.
    final bool hasPhoto = resolvedPhoto != null && resolvedPhoto.isNotEmpty;
    final int cacheWidth =
        (size * MediaQuery.devicePixelRatioOf(context)).round();

    Widget child;
    if (hasPhoto) {
      if (kIsWeb) {
        child = _buildWebImage(resolved, resolvedPhoto, cacheWidth);
      } else {
        child = ClipOval(
          child: Image.file(
            File(resolvedPhoto),
            width: size,
            height: size,
            fit: BoxFit.cover,
            cacheWidth: cacheWidth,
            errorBuilder: (_, __, ___) {
              // Bila bukan berkas lokal yang valid (mis. mock/base64), coba decode memory
              return _buildWebImage(resolved, resolvedPhoto, cacheWidth);
            },
          ),
        );
      }
    } else {
      child = _initialsWidget(resolved);
    }

    final Duration swapDuration = AppMotion.of(context, AppMotion.stateSwap);
    final Widget animatedContent = swapDuration == Duration.zero
        ? child
        : AnimatedSwitcher(
            duration: swapDuration,
            switchInCurve: AppMotion.easeOut,
            switchOutCurve: AppMotion.easeOut,
            child: KeyedSubtree(
              key: ValueKey<String?>(resolvedPhoto),
              child: child,
            ),
          );

    final Widget rawAvatarBox = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: hasPhoto ? Colors.transparent : AppColors.accentPink,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.ink, width: AppSizes.borderThick),
      ),
      child: animatedContent,
    );

    final Widget avatarBox = heroTag == null
        ? rawAvatarBox
        : HeroMode(
            enabled: !AppMotion.isReduced(context),
            child: Hero(
              tag: heroTag!,
              createRectTween: (Rect? begin, Rect? end) =>
                  MaterialRectCenterArcTween(begin: begin, end: end),
              flightShuttleBuilder: (
                BuildContext flightContext,
                Animation<double> animation,
                HeroFlightDirection flightDirection,
                BuildContext fromHeroContext,
                BuildContext toHeroContext,
              ) =>
                  _buildFlightShuttle(
                hasPhoto: hasPhoto,
                resolvedInitials: resolved,
                photoPath: resolvedPhoto,
              ),
              child: Material(
                type: MaterialType.transparency,
                child: rawAvatarBox,
              ),
            ),
          );

    if (onTap == null) {
      return Semantics(
        label: semanticLabel ?? 'Avatar profil $resolved',
        child: InkWell(
          onTap: null,
          borderRadius: BorderRadius.circular(size / 2),
          child: avatarBox,
        ),
      );
    }

    return Semantics(
      button: true,
      excludeSemantics: true,
      label: semanticLabel ?? 'Pengaturan profil',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: Center(widthFactor: 1, heightFactor: 1, child: avatarBox),
        ),
      ),
    );
  }

  Widget _buildWebImage(String fallback, String path, int cacheWidth) {
    if (path.isEmpty) {
      return _initialsWidget(fallback);
    }
    try {
      final String clean = path.contains(',') ? path.split(',').last : path;
      final bytes = base64Decode(clean);
      return ClipOval(
        child: Image.memory(
          bytes,
          width: size,
          height: size,
          fit: BoxFit.cover,
          cacheWidth: cacheWidth,
          errorBuilder: (_, __, ___) => _initialsWidget(fallback),
        ),
      );
    } catch (_) {
      return _initialsWidget(fallback);
    }
  }

  Widget _buildFlightShuttle({
    required bool hasPhoto,
    required String resolvedInitials,
    required String? photoPath,
  }) {
    Widget inner;
    if (hasPhoto && photoPath != null && photoPath.isNotEmpty) {
      if (kIsWeb) {
        inner = _buildShuttleWebImage(resolvedInitials, photoPath);
      } else {
        inner = ClipOval(
          child: Image.file(
            File(photoPath),
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                _buildShuttleWebImage(resolvedInitials, photoPath),
          ),
        );
      }
    } else {
      inner = _shuttleInitials(resolvedInitials);
    }

    return Material(
      type: MaterialType.transparency,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: hasPhoto ? Colors.transparent : AppColors.accentPink,
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.ink,
            width: AppSizes.borderThick,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.borderThick),
          child: inner,
        ),
      ),
    );
  }

  Widget _buildShuttleWebImage(String fallback, String path) {
    try {
      final String clean = path.contains(',') ? path.split(',').last : path;
      final bytes = base64Decode(clean);
      return ClipOval(
        child: Image.memory(
          bytes,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _shuttleInitials(fallback),
        ),
      );
    } catch (_) {
      return _shuttleInitials(fallback);
    }
  }

  Widget _shuttleInitials(String text) => Center(
        child: FractionallySizedBox(
          widthFactor: 0.62,
          heightFactor: 0.62,
          child: FittedBox(
            fit: BoxFit.contain,
            child: Text(
              text,
              maxLines: 1,
              style: AppTextStyles.titleLg.copyWith(
                fontWeight: FontWeight.w900,
                color: AppColors.ink,
              ),
            ),
          ),
        ),
      );

  Widget _initialsWidget(String text) => Text(
        text,
        style: AppTextStyles.caption.copyWith(
          fontSize: (size * 0.34).clamp(11.0, 26.0),
          fontWeight: FontWeight.w900,
        ),
      );
}

/// AppBar editorial standar yang selaras dengan [AppHeader].
PreferredSizeWidget remediAppBar(
  BuildContext context,
  String subtitle, {
  bool showBack = false,
  bool showBorder = false,

  /// `true` saat kuis berlangsung: avatar tetap terlihat dan dapat
  /// ditekan, tetapi menampilkan pesan pembatasan, bukan membuka
  /// Pengaturan (audit §4). Timer dan jawaban kuis tidak tersentuh.
  bool profileLocked = false,

  /// `true` saat sudah berada di [SettingsPage] agar avatar tidak mendorong
  /// halaman pengaturan secara berulang.
  bool disableProfileTap = false,
}) {
  final String kelas = context.select<AppController, String>(
    (AppController c) => c.profile?.className ?? 'SMA Kelas 10',
  );
  // 8P.5: avatar header wajib menampilkan foto yang diunggah pengguna —
  // ambil photoPath langsung dari state profil, bukan mengandalkan pemanggil.
  final String? photoPath = context.select<AppController, String?>(
    (AppController c) => c.profile?.photoPath,
  );
  final double textScale =
      MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 1.45);
  final double toolbarHeight = math.max(88.0, 80.0 * textScale);

  return AppBar(
    backgroundColor: AppColors.background,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    automaticallyImplyLeading: false,
    titleSpacing: 0,
    toolbarHeight: toolbarHeight,
    title: NeoTopBar(
      subtitle: subtitle,
      className: kelas,
      photoPath: photoPath,
      showBack: showBack,
      elevated: showBorder,
      profileLocked: profileLocked,
      disableProfileTap: disableProfileTap,
    ),
  );
}
