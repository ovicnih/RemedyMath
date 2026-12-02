import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/app_controller.dart';
import '../../core/app_colors.dart';
import '../../core/app_sizes.dart';
import '../../core/app_text_styles.dart';
import '../../models/models.dart';
import '../widgets/common.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _school = TextEditingController();
  String _kelas = 'SMA Kelas 10';
  bool _submitting = false;
  bool _submittedOnce = false;

  @override
  void dispose() {
    _name.dispose();
    _school.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    if (!_submittedOnce) setState(() => _submittedOnce = true);
    if (!_form.currentState!.validate()) return;
    setState(() => _submitting = true);
    try {
      await context.read<AppController>().saveProfile(UserProfile(
            name: _name.text.trim(),
            className: _kelas,
            school: _school.text.trim(),
          ));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.spaceLg,
              AppSizes.spaceLg,
              AppSizes.spaceLg,
              AppSizes.spaceXl,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const NeoReveal(
                    index: 0,
                    child: _OnboardingMasthead(),
                  ),
                  const SizedBox(height: AppSizes.spaceLg),
                  const NeoReveal(
                    index: 1,
                    child: _FeatureBentoRow(),
                  ),
                  const SizedBox(height: AppSizes.spaceLg),
                  NeoReveal(
                    index: 2,
                    child: NeoCard(
                      color: AppColors.surface,
                      padding: const EdgeInsets.all(AppSizes.spaceLg),
                      child: Form(
                        key: _form,
                        autovalidateMode: _submittedOnce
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
                              'Digunakan untuk mempersonalisasi rute remedial dan '
                              'catatan progres IRT.',
                              style: AppTextStyles.bodyMd.copyWith(
                                color: AppColors.inkMuted,
                              ),
                            ),
                            const SizedBox(height: AppSizes.spaceLg),
                            TextFormField(
                              controller: _name,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              autofillHints: const <String>[AutofillHints.name],
                              decoration: const InputDecoration(
                                labelText: 'Nama lengkap',
                                hintText: 'Contoh: Nadia Putri',
                                prefixIcon: Icon(Icons.person_outline_rounded),
                              ),
                              validator: (String? v) =>
                                  (v == null || v.trim().isEmpty)
                                      ? 'Nama wajib diisi'
                                      : null,
                            ),
                            const SizedBox(height: AppSizes.spaceMd),
                            DropdownButtonFormField<String>(
                              value: _kelas,
                              isExpanded: true,
                              style: AppTextStyles.bodyLg,
                              decoration: const InputDecoration(
                                labelText: 'Kelas',
                                prefixIcon: Icon(Icons.class_outlined),
                              ),
                              items: const <String>[
                                'SMA Kelas 10',
                                'SMA Kelas 11',
                                'SMA Kelas 12',
                              ]
                                  .map((String k) => DropdownMenuItem<String>(
                                        value: k,
                                        child: Text(k, style: AppTextStyles.bodyLg),
                                      ))
                                  .toList(),
                              onChanged: _submitting
                                  ? null
                                  : (String? v) =>
                                      setState(() => _kelas = v ?? _kelas),
                            ),
                            const SizedBox(height: AppSizes.spaceMd),
                            TextFormField(
                              controller: _school,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) => _submit(),
                              decoration: const InputDecoration(
                                labelText: 'Asal sekolah (opsional)',
                                hintText: 'Contoh: SMAN 1 Bandung',
                                prefixIcon: Icon(Icons.school_outlined),
                              ),
                            ),
                            const SizedBox(height: AppSizes.spaceLg),
                            NeoButton(
                              expand: true,
                              color: AppColors.accentYellow,
                              icon: _submitting
                                  ? null
                                  : Icons.arrow_forward_rounded,
                              label:
                                  _submitting ? 'Menyimpan...' : 'Mulai Belajar',
                              onPressed: _submitting ? null : _submit,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceMd),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      const Icon(
                        Icons.lock_outline_rounded,
                        size: 14,
                        color: AppColors.inkMuted,
                      ),
                      const SizedBox(width: AppSizes.spaceXs),
                      Flexible(
                        child: Text(
                          'Data tersimpan lokal hanya di perangkat ini.',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.labelSm.copyWith(
                            color: AppColors.inkMuted,
                          ),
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

class _OnboardingMasthead extends StatelessWidget {
  const _OnboardingMasthead();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            const AppLogo(size: 52),
            const SizedBox(width: AppSizes.spaceMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const EyebrowLabel(
                    label: 'DIAGNOSTIK & REMEDIAL IRT',
                    color: AppColors.surfaceWarm,
                  ),
                  const SizedBox(height: AppSizes.spaceXs),
                  Text.rich(
                    TextSpan(
                      text: AppLogo.brandName,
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
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.spaceSm),
        Text(
          'Temukan akar kelemahan matematikamu dan tuntaskan lewat rute '
          'belajar personal.',
          style: AppTextStyles.bodyMd.copyWith(color: AppColors.inkMuted),
        ),
      ],
    );
  }
}

class _FeatureBentoRow extends StatelessWidget {
  const _FeatureBentoRow();

  @override
  Widget build(BuildContext context) {
    final bool largeScale =
        MediaQuery.textScalerOf(context).scale(1.0) >= 1.25;

    final Widget card1 = NeoCard(
      color: AppColors.surfaceWarm,
      borderWidth: AppSizes.borderThin,
      shadowOffset: AppSizes.shadowSmallOffset,
      padding: const EdgeInsets.all(AppSizes.spaceMd),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.accentYellow,
              borderRadius: AppSizes.radius(AppSizes.radiusChip),
              border: Border.all(
                color: AppColors.ink,
                width: AppSizes.borderThin,
              ),
            ),
            child: const Icon(
              Icons.quiz_outlined,
              size: 17,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(width: AppSizes.spaceSm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const Text(
                  '15 Soal Adaptif',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleSm,
                ),
                Text(
                  'Kalibrasi Rasch IRT',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    final Widget card2 = NeoCard(
      color: AppColors.surface,
      borderWidth: AppSizes.borderThin,
      shadowOffset: AppSizes.shadowSmallOffset,
      padding: const EdgeInsets.all(AppSizes.spaceMd),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.accentViolet,
              borderRadius: AppSizes.radius(10),
              border: Border.all(
                color: AppColors.ink,
                width: AppSizes.borderThin,
              ),
            ),
            child: const Icon(
              Icons.route_rounded,
              size: 16,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(width: AppSizes.spaceSm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const Text(
                  'Peta Akar',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleSm,
                ),
                Text(
                  'Rute Remedial',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    if (largeScale) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          card1,
          const SizedBox(height: AppSizes.spaceSm),
          card2,
        ],
      );
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(flex: 6, child: card1),
          const SizedBox(width: AppSizes.spaceSm),
          Expanded(flex: 5, child: card2),
        ],
      ),
    );
  }
}
