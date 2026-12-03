import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../controllers/app_controller.dart';
import '../../core/app_colors.dart';
import '../../core/app_motion.dart';
import '../../core/app_sizes.dart';
import '../../core/app_text_styles.dart';
import '../../core/neo_page_route.dart';
import '../../models/models.dart';
import '../../services/profile_image_service.dart';
import '../widgets/common.dart';
import 'crop_page.dart';

part 'settings_sections.dart';

/// Halaman Pengaturan: editor profil lokal dan keluar akun.
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final GlobalKey<_ProfileFormState> _formKey = GlobalKey<_ProfileFormState>();
  bool _scrolled = false;

  bool _onScroll(ScrollNotification notification) {
    final bool next = notification.metrics.pixels > 4;
    if (next != _scrolled) {
      setState(() => _scrolled = next);
    }
    return false;
  }

  Future<void> _confirmLogout(BuildContext context, AppController c) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => const _ConfirmActionDialog(
        title: 'Konfirmasi Logout',
        message: 'Yakin ingin keluar? Semua data lokal akan dihapus dan '
            'kamu akan kembali ke halaman Onboarding.',
        confirmLabel: 'Logout',
        confirmColor: AppColors.accentPink,
      ),
    );

    if (confirmed == true && context.mounted) {
      await c.resetAll();
      if (context.mounted) {
        Navigator.of(context).popUntil((Route<dynamic> r) => r.isFirst);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppController c = context.watch<AppController>();
    final UserProfile? profile = c.profile;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: remediAppBar(
        context,
        'Pengaturan',
        showBack: true,
        showBorder: _scrolled,
        disableProfileTap: true,
      ),
      body: SafeArea(
        child: NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.spaceLg,
                  AppSizes.spaceSm,
                  AppSizes.spaceLg,
                  AppSizes.space2xl,
                ),
                children: <Widget>[
                  const _SettingsMasthead(),
                  const SizedBox(height: AppSizes.spaceMd),
                  _ProfileForm(key: _formKey, profile: profile),
                  const SizedBox(height: AppSizes.spaceLg),
                  _SettingsSettle(
                    beginInterval: 0.34,
                    child: _LogoutCard(
                      onLogout: () => _confirmLogout(context, c),
                    ),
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

class _ProfileForm extends StatefulWidget {
  const _ProfileForm({super.key, required this.profile});
  final UserProfile? profile;

  @override
  State<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<_ProfileForm> {
  static const List<String> _defaultClasses = <String>[
    'SMA Kelas 10',
    'SMA Kelas 11',
    'SMA Kelas 12',
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _schoolController = TextEditingController();
  final FocusNode _nameFocus = FocusNode();
  final FocusNode _schoolFocus = FocusNode();
  final ValueNotifier<String> _selectedClass = ValueNotifier<String>(
    'SMA Kelas 10',
  );
  final ValueNotifier<String?> _photoPath = ValueNotifier<String?>(null);

  bool _pickingPhoto = false;
  bool _saving = false;
  bool _submitted = false;
  int _shakeCount = 0;
  late List<String> _classOptions;

  @override
  void initState() {
    super.initState();
    _syncFromProfile(widget.profile);
  }

  @override
  void didUpdateWidget(covariant _ProfileForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.profile?.photoPath != widget.profile?.photoPath) {
      _photoPath.value = widget.profile?.photoPath;
    }
    if (oldWidget.profile != widget.profile && !_hasUnsavedChanges) {
      _syncFromProfile(widget.profile);
    }
  }

  void _syncFromProfile(UserProfile? p) {
    final String cls =
        (p?.className.trim().isNotEmpty ?? false)
            ? p!.className.trim()
            : _defaultClasses.first;
    _classOptions = _defaultClasses.contains(cls)
        ? List<String>.from(_defaultClasses)
        : <String>[cls, ..._defaultClasses];
    _nameController.text = p?.name ?? '';
    _schoolController.text = p?.school ?? '';
    _selectedClass.value = cls;
    _photoPath.value = p?.photoPath;
  }

  bool get _hasUnsavedChanges {
    final UserProfile? p = widget.profile;
    if (p == null) {
      return _nameController.text.trim().isNotEmpty ||
          _schoolController.text.trim().isNotEmpty ||
          _photoPath.value != null;
    }
    return _nameController.text.trim() != p.name.trim() ||
        _selectedClass.value.trim() != p.className.trim() ||
        _schoolController.text.trim() != p.school.trim() ||
        _photoPath.value != p.photoPath;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _schoolController.dispose();
    _nameFocus.dispose();
    _schoolFocus.dispose();
    _selectedClass.dispose();
    _photoPath.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    if (_pickingPhoto) return;
    setState(() => _pickingPhoto = true);
    try {
      final PickedProfilePhoto? picked =
          await ProfileImageService.pickFromGallery();
      if (picked == null || !mounted) return;

      final Uint8List? cropped = await Navigator.of(context).push<Uint8List>(
        NeoPageRoute<Uint8List>(
          style: NeoRouteStyle.slideUp,
          fullscreenDialog: true,
          builder: (_) => CropPage(rawBytes: picked.rawBytes),
        ),
      );

      // Pengguna menekan Batal atau Kembali pada CropPage → jangan ubah foto.
      if (cropped == null || !mounted) return;

      final String? previousPath = _photoPath.value;
      final String path = await ProfileImageService.persistCroppedBytes(
        bytes: cropped,
        originalPath: picked.originalPath,
      );
      if (!mounted) return;
      if (previousPath != null && previousPath != path) {
        await ProfileImageService.evictCachedPath(previousPath);
      }
      await ProfileImageService.evictCachedPath(path);
      if (!mounted) return;

      final AppController c = context.read<AppController>();
      final UserProfile base = c.profile ??
          UserProfile(
            name: _nameController.text.trim().isNotEmpty
                ? _nameController.text.trim()
                : 'Siswa',
            className: _selectedClass.value,
            school: _schoolController.text.trim(),
          );
      _photoPath.value = path;
      await c.saveProfile(base.copyWith(photoPath: path));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Foto profil diperbarui')),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal memuat gambar dari perangkat.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _pickingPhoto = false);
    }
  }

  Future<void> _saveProfile() async {
    if (!_submitted) setState(() => _submitted = true);
    if (_saving) return;
    if (!_formKey.currentState!.validate()) {
      HapticFeedback.mediumImpact();
      setState(() => _shakeCount++);
      _nameFocus.requestFocus();
      return;
    }
    setState(() => _saving = true);
    try {
      final AppController c = context.read<AppController>();
      final String? photo = _photoPath.value;
      final UserProfile updated = UserProfile(
        name: _nameController.text.trim(),
        className: _selectedClass.value,
        school: _schoolController.text.trim(),
        photoPath: photo,
      );
      await ProfileImageService.evictCachedPath(photo);
      await c.saveProfile(updated);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profil disimpan')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal menyimpan perubahan profil.')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _handlePopInvoked(bool didPop, Object? _) async {
    if (didPop || !mounted) return;
    final bool? discard = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => const _ConfirmActionDialog(
        title: 'Buang perubahan?',
        message:
            'Ada perubahan profil yang belum disimpan. Keluar tanpa menyimpan?',
        confirmLabel: 'Buang',
        confirmColor: AppColors.accentYellow,
      ),
    );
    if (discard == true && mounted) {
      _syncFromProfile(widget.profile);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final Listenable formSignals = Listenable.merge(<Listenable>[
      _nameController,
      _schoolController,
      _selectedClass,
      _photoPath,
    ]);

    return ListenableBuilder(
      listenable: formSignals,
      builder: (BuildContext context, Widget? formCard) {
        final bool dirty = _hasUnsavedChanges;
        final String displayName = _nameController.text.trim().isNotEmpty
            ? _nameController.text.trim()
            : (widget.profile?.name ?? 'Siswa');
        final String displayClass = _selectedClass.value;
        final String liveInitials = ProfileImageService.safeInitials(
          _nameController.text,
          fallback: widget.profile?.initials ?? '?',
        );

        return PopScope(
          canPop: !dirty && !_saving,
          onPopInvokedWithResult: _handlePopInvoked,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _ProfileHeroCard(
                displayName: displayName,
                displayClass: displayClass,
                initials: liveInitials,
                photoPath: _photoPath.value,
                pickingPhoto: _pickingPhoto,
                onPickImage: _pickImage,
              ),
              const SizedBox(height: AppSizes.spaceLg),
              formCard!,
              if (AppMotion.isReduced(context)) ...<Widget>[
                if (dirty) ...<Widget>[
                  const SizedBox(height: AppSizes.spaceSm),
                  const _UnsavedChangesBanner(),
                ],
              ] else
                AnimatedCrossFade(
                  duration: AppMotion.questionSwap,
                  firstCurve: AppMotion.easeOut,
                  secondCurve: AppMotion.easeOut,
                  sizeCurve: AppMotion.easeDrawer,
                  alignment: Alignment.topCenter,
                  crossFadeState: dirty
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  firstChild: const SizedBox(width: double.infinity),
                  secondChild: const Padding(
                    padding: EdgeInsets.only(top: AppSizes.spaceSm),
                    child: _UnsavedChangesBanner(),
                  ),
                ),
            ],
          ),
        );
      },
      child: _SettingsSettle(
        beginInterval: 0.22,
        child: NeoCard(
        color: AppColors.surface,
        padding: const EdgeInsets.all(AppSizes.spaceLg),
        child: Form(
          key: _formKey,
          autovalidateMode: _submitted
              ? AutovalidateMode.onUserInteraction
              : AutovalidateMode.disabled,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SectionTitle(
                'Edit Profil',
                icon: Icons.badge_outlined,
                iconBackground: AppColors.surfaceWarm,
              ),
              const SizedBox(height: AppSizes.spaceMd),
              NeoShake(
                trigger: _shakeCount,
                child: NeoFocusFrame(
                  focusNode: _nameFocus,
                  child: TextFormField(
                    controller: _nameController,
                    focusNode: _nameFocus,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.words,
                    onFieldSubmitted: (_) => _schoolFocus.requestFocus(),
                    decoration: const InputDecoration(
                      labelText: 'Nama Lengkap *',
                      hintText: 'Masukkan nama',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                    validator: (String? value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Nama wajib diisi';
                      }
                      return null;
                    },
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.spaceMd),
              ValueListenableBuilder<String>(
                valueListenable: _selectedClass,
                builder: (BuildContext context, String currentClass, _) {
                  return DropdownButtonFormField<String>(
                    value: currentClass,
                    isExpanded: true,
                    style: AppTextStyles.bodyLg,
                    decoration: const InputDecoration(
                      labelText: 'Kelas',
                      prefixIcon: Icon(Icons.class_outlined),
                    ),
                    items: _classOptions
                        .map(
                          (String k) => DropdownMenuItem<String>(
                            value: k,
                            child: Text(k, style: AppTextStyles.bodyLg),
                          ),
                        )
                        .toList(),
                    onChanged: _saving
                        ? null
                        : (String? v) {
                            if (v != null) _selectedClass.value = v;
                          },
                  );
                },
              ),
              const SizedBox(height: AppSizes.spaceMd),
              NeoFocusFrame(
                focusNode: _schoolFocus,
                child: TextFormField(
                  controller: _schoolController,
                  focusNode: _schoolFocus,
                  textInputAction: TextInputAction.done,
                  textCapitalization: TextCapitalization.words,
                  onFieldSubmitted: (_) => _saveProfile(),
                  decoration: const InputDecoration(
                    labelText: 'Asal Sekolah',
                    hintText: 'Nama sekolah',
                    prefixIcon: Icon(Icons.school_outlined),
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.spaceLg),
              NeoButton(
                expand: true,
                color: AppColors.accentYellow,
                icon: _saving ? null : Icons.save_outlined,
                label: _saving ? 'Menyimpan...' : 'Simpan Profil',
                onPressed: _saving ? null : _saveProfile,
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}
