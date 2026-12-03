part of 'settings_page.dart';

class _SettingsMasthead extends StatelessWidget {
  const _SettingsMasthead();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const EyebrowLabel(
          label: 'PROFIL & AKUN',
          color: AppColors.accentViolet,
        ),
        const SizedBox(height: AppSizes.spaceSm),
        Text.rich(
          TextSpan(
            text: 'Pengaturan profil',
            children: <InlineSpan>[
              TextSpan(
                text: '.',
                style: AppTextStyles.displayLg.copyWith(
                  color: AppColors.accentPink,
                ),
              ),
            ],
          ),
          style: AppTextStyles.displayLg,
        ),
      ],
    );
  }
}

class _ProfileHeroCard extends StatelessWidget {
  const _ProfileHeroCard({
    required this.displayName,
    required this.displayClass,
    required this.initials,
    required this.photoPath,
    required this.pickingPhoto,
    required this.onPickImage,
  });

  final String displayName;
  final String displayClass;
  final String initials;
  final String? photoPath;
  final bool pickingPhoto;
  final VoidCallback onPickImage;

  @override
  Widget build(BuildContext context) {
    return NeoCard(
      color: AppColors.accentYellow,
      padding: const EdgeInsets.all(AppSizes.spaceLg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          ProfileAvatar(
            initials: initials,
            size: 72,
            photoPath: photoPath,
            heroTag: ProfileAvatar.heroTagProfile,
            semanticLabel: 'Ubah foto profil',
            onTap: pickingPhoto ? null : onPickImage,
          ),
          const SizedBox(width: AppSizes.spaceMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  displayName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleLg,
                ),
                const SizedBox(height: 2),
                Text(
                  displayClass,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyMd,
                ),
                const SizedBox(height: AppSizes.spaceSm),
                Wrap(
                  spacing: AppSizes.spaceSm,
                  runSpacing: AppSizes.spaceXs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    NeoButton(
                      compact: true,
                      color: AppColors.surface,
                      shadowOffset: AppSizes.shadowSmallOffset,
                      icon: Icons.camera_alt_outlined,
                      iconSize: 16,
                      textStyle: AppTextStyles.labelSm.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                      label: pickingPhoto ? 'Memuat...' : 'Ganti foto',
                      onPressed: pickingPhoto ? null : onPickImage,
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Icon(
                          Icons.lock_outline_rounded,
                          size: 13,
                          color: AppColors.inkMuted,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            'Tersimpan lokal',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.inkMuted,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UnsavedChangesBanner extends StatelessWidget {
  const _UnsavedChangesBanner();

  @override
  Widget build(BuildContext context) {
    return NeoCard(
      color: AppColors.surfaceWarm,
      shadowOffset: AppSizes.shadowSmallOffset,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.spaceMd,
        vertical: AppSizes.spaceSm,
      ),
      child: Row(
        children: <Widget>[
          const Icon(
            Icons.info_outline_rounded,
            size: 18,
            color: AppColors.ink,
          ),
          const SizedBox(width: AppSizes.spaceSm),
          Expanded(
            child: Text(
              'Perubahan belum disimpan. Tekan "Simpan Profil" untuk menerapkan.',
              style: AppTextStyles.labelSm.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _LogoutCard extends StatelessWidget {
  const _LogoutCard({required this.onLogout});

  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return NeoCard(
      color: AppColors.surface,
      padding: const EdgeInsets.all(AppSizes.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SectionTitle(
            'Keluar dari akun',
            icon: Icons.logout_rounded,
            iconBackground: AppColors.accentPink,
          ),
          const SizedBox(height: AppSizes.spaceSm),
          Text(
            'Semua data profil, riwayat tes, dan progres remedial akan '
            'dihapus dari perangkat ini. Tindakan ini tidak dapat dibatalkan.',
            style: AppTextStyles.bodyMd.copyWith(color: AppColors.inkMuted),
          ),
          const SizedBox(height: AppSizes.spaceLg),
          NeoButton(
            expand: true,
            color: AppColors.accentPink,
            icon: Icons.logout_rounded,
            label: 'Logout',
            onPressed: onLogout,
          ),
        ],
      ),
    );
  }
}

class _ConfirmActionDialog extends StatelessWidget {
  const _ConfirmActionDialog({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.confirmColor,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final Color confirmColor;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(title),
      content: Text(message),
      actionsPadding: const EdgeInsets.fromLTRB(
        AppSizes.spaceLg,
        0,
        AppSizes.spaceLg,
        AppSizes.spaceLg,
      ),
      actions: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: NeoButton(
                expand: true,
                compact: true,
                color: AppColors.surface,
                shadowOffset: AppSizes.shadowSmallOffset,
                label: 'Batal',
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ),
            const SizedBox(width: AppSizes.spaceSm),
            Expanded(
              child: NeoButton(
                expand: true,
                compact: true,
                color: confirmColor,
                shadowOffset: AppSizes.shadowSmallOffset,
                label: confirmLabel,
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SettingsSettle extends StatelessWidget {
  const _SettingsSettle({required this.child, this.beginInterval = 0.22});

  final Widget child;
  final double beginInterval;

  @override
  Widget build(BuildContext context) {
    return NeoReveal(
      index: beginInterval > 0.25 ? 1 : 0,
      slideY: 12.0,
      child: child,
    );
  }
}
