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

/// Logo aplikasi: kotak 40×40 dengan glif sigma.
///
/// Bentuk sesuai desain `UI-REFERENCE.md` §4.1 item 1: bg `#E2F16D`,
/// radius 10, border 3 px, bayangan `Offset(3, 3)`.
///
/// [bordered] dan [shadowed] bisa dimatikan untuk logo besar yang berdiri
/// sendiri — misalnya di halaman onboarding, yang tidak memakai border
/// keliling.
///
/// Glif pakai teks sigma, bukan `Icon(Icons...)`: logo adalah brand mark,
/// bukan ikon fungsional. Tabel ikon §5.4 memetakan peran "logo / mark"
/// ke `Icons.functions`, tapi lambang sigma jauh lebih terbaca sebagai
/// matematika pada ukuran 22 px.
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 40,
    this.bordered = true,
    this.shadowed = true,

    /// Path asset logo (default konstanta terpusat). Diisi path kosong
    /// dari test untuk memicu fallback glyph.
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

  /// Border 3 px di sekeliling. Default `true`.
  final bool bordered;

  /// Bayangan `Offset(3, 3)`. Default `true`.
  final bool shadowed;

  /// Path asset logo buatan pengguna (8R.5).
  final String logoPath;

  @override
  Widget build(BuildContext context) {
    final int cacheWidth =
        (size * MediaQuery.devicePixelRatioOf(context)).round();
    final BorderRadius radius = AppSizes.radius(AppSizes.radiusChip);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: shadowed ? AppSizes.shadowLogoOffset : null,
      ),
      child: SizedBox(
        width: size,
        height: size,
        // 8S.1: logo baru (lime #E2F16D + charcoal #1A1A1A) sudah punya bingkai
        // rounded-square sendiri; shadow tetap diterapkan untuk hero mark.
        // Bila aset gagal dimuat, jatuh kembali ke kotak kuning berglif 'Σ'.
        child: ClipRRect(
          borderRadius: radius,
          child: Image.asset(
            logoPath,
            width: size,
            height: size,
            fit: BoxFit.contain,
            cacheWidth: cacheWidth,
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
                        width: AppSizes.borderThick,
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

    final Widget rawAvatarBox = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: hasPhoto ? Colors.transparent : AppColors.accentPink,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.ink, width: AppSizes.borderThick),
      ),
      child: child,
    );

    final Widget avatarBox = heroTag == null
        ? rawAvatarBox
        : HeroMode(
            enabled: !AppMotion.isReduced(context),
            child: Hero(
              tag: heroTag!,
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
