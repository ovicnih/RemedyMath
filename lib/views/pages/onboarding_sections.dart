part of 'onboarding_page.dart';

class _SignupFormView extends StatelessWidget {
  const _SignupFormView({
    required this.formKey,
    required this.nameController,
    required this.schoolController,
    required this.nameFocus,
    required this.schoolFocus,
    required this.selectedClass,
    required this.submitting,
    required this.submittedOnce,
    required this.shakeCount,
    required this.onClassChanged,
    required this.onBack,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController schoolController;
  final FocusNode nameFocus;
  final FocusNode schoolFocus;
  final String selectedClass;
  final bool submitting;
  final bool submittedOnce;
  final int shakeCount;
  final ValueChanged<String> onClassChanged;
  final VoidCallback onBack;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double minH = math.max(
          0.0,
          constraints.maxHeight - (AppSizes.spaceMd + AppSizes.spaceXl),
        );
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.spaceLg,
            AppSizes.spaceMd,
            AppSizes.spaceLg,
            AppSizes.spaceXl,
          ),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 520, minHeight: minH),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _SignupHeaderRow(enabled: !submitting, onBack: onBack),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSizes.spaceMd,
                    ),
                    child: NeoCard(
                      color: AppColors.surface,
                      padding: const EdgeInsets.all(AppSizes.spaceLg),
                      child: Form(
                        key: formKey,
                        autovalidateMode: submittedOnce
                            ? AutovalidateMode.onUserInteraction
                            : AutovalidateMode.disabled,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            const Align(
                              alignment: Alignment.centerLeft,
                              child: EyebrowLabel(label: 'Profil Siswa'),
                            ),
                            const SizedBox(height: AppSizes.spaceSm),
                            const Text(
                              'Siapkan profil belajarmu',
                              style: AppTextStyles.titleLg,
                            ),
                            const SizedBox(height: AppSizes.spaceXs),
                            Text(
                              'Untuk personalisasi rute remedial dan kalibrasi skor IRT.',
                              style: AppTextStyles.bodyMd.copyWith(
                                color: AppColors.inkMuted,
                              ),
                            ),
                            const SizedBox(height: AppSizes.spaceLg),
                            NeoShake(
                              trigger: shakeCount,
                              child: NeoFocusFrame(
                                focusNode: nameFocus,
                                child: TextFormField(
                                  controller: nameController,
                                  focusNode: nameFocus,
                                  textCapitalization: TextCapitalization.words,
                                  textInputAction: TextInputAction.next,
                                  autofillHints: const <String>[
                                    AutofillHints.name,
                                  ],
                                  onFieldSubmitted: (_) =>
                                      schoolFocus.requestFocus(),
                                  decoration: const InputDecoration(
                                    labelText: 'Nama lengkap',
                                    hintText: 'Contoh: Nadia Putri',
                                    prefixIcon: Icon(
                                      Icons.person_outline_rounded,
                                    ),
                                  ),
                                  validator: (String? v) =>
                                      (v == null || v.trim().isEmpty)
                                          ? 'Nama wajib diisi'
                                          : null,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSizes.spaceMd),
                            _ClassPillSelector(
                              value: selectedClass,
                              enabled: !submitting,
                              onChanged: onClassChanged,
                            ),
                            const SizedBox(height: AppSizes.spaceMd),
                            NeoFocusFrame(
                              focusNode: schoolFocus,
                              child: TextFormField(
                                controller: schoolController,
                                focusNode: schoolFocus,
                                textCapitalization: TextCapitalization.words,
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) => onSubmit(),
                                decoration: const InputDecoration(
                                  labelText: 'Asal sekolah (opsional)',
                                  hintText: 'Contoh: SMAN 1 Bandung',
                                  prefixIcon: Icon(Icons.school_outlined),
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSizes.spaceLg),
                            NeoButton(
                              expand: true,
                              color: AppColors.accentYellow,
                              icon: submitting
                                  ? null
                                  : Icons.arrow_forward_rounded,
                              label: submitting
                                  ? 'Menyimpan...'
                                  : 'Mulai Belajar',
                              onPressed: submitting ? null : onSubmit,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Text(
                    'Bisa diubah kapan saja di Pengaturan Profil.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.labelSm.copyWith(
                      color: AppColors.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SignupHeaderRow extends StatelessWidget {
  const _SignupHeaderRow({required this.enabled, required this.onBack});

  final bool enabled;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        NeoCard(
          color: AppColors.accentYellow,
          borderWidth: AppSizes.borderThin,
          shadowOffset: AppSizes.shadowSmallOffset,
          padding: const EdgeInsets.all(AppSizes.spaceSm + 2),
          semanticLabel: 'Kembali',
          onTap: enabled ? onBack : null,
          child: const Icon(
            Icons.arrow_back_rounded,
            size: 20,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(width: AppSizes.spaceSm),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const AppLogo(size: 32),
                const SizedBox(width: AppSizes.spaceSm),
                Text.rich(
                  TextSpan(
                    text: AppLogo.brandName,
                    children: <InlineSpan>[
                      TextSpan(
                        text: '.',
                        style: AppTextStyles.titleMd.copyWith(
                          color: AppColors.accentPink,
                        ),
                      ),
                    ],
                  ),
                  style: AppTextStyles.titleMd,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
