import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:remedy_math/controllers/app_controller.dart';
import 'package:remedy_math/core/app_theme.dart';
import 'package:remedy_math/main.dart';
import 'package:remedy_math/views/pages/onboarding_page.dart';
import 'package:remedy_math/views/pages/root_shell.dart';
import 'package:remedy_math/views/widgets/common.dart';

void main() {
  testWidgets(
      'T19 Auth Gate menampilkan Google offline snackbar, Lanjutkan sebagai Tamu -> Siapkan profil belajarmu -> RootShell, & logo tanpa shadow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues(<String, Object>{});
    final AppController controller = AppController();
    await tester.runAsync(() => controller.init());
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider<AppController>.value(
        value: controller,
        child: const RemedyMathApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingPage), findsOneWidget);
    expect(find.text('Masuk dengan Google'), findsOneWidget);
    expect(find.text('Lanjutkan sebagai Tamu'), findsOneWidget);
    expect(find.text('Daftar'), findsOneWidget);

    final AppLogo gateLogo = tester.widget<AppLogo>(find.byType(AppLogo));
    expect(gateLogo.shadowed, isFalse);

    // Tap Masuk dengan Google -> SnackBar sopan mode offline, tetap di Onboarding.
    await tester.tap(find.text('Masuk dengan Google'));
    await tester.pump();
    expect(
      find.textContaining('Login Google belum tersedia pada mode offline'),
      findsOneWidget,
    );
    expect(controller.profile, isNull);

    // Tap Lanjutkan sebagai Tamu -> masuk ke form Siapkan profil belajarmu.
    await tester.tap(find.text('Lanjutkan sebagai Tamu'));
    await tester.pumpAndSettle();

    expect(controller.profile, isNull);
    expect(find.text('Siapkan profil belajarmu'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'Tamu Belajar');
    await tester.runAsync(() async {});
    await tester.tap(find.text('Mulai Belajar'));
    await tester.pumpAndSettle();

    expect(find.byType(RootShell), findsOneWidget);
    expect(controller.profile?.name, 'Tamu Belajar');
    expect(controller.profile?.className, 'SMA Kelas 10');

    final AppLogo topbarLogo =
        tester.widget<AppLogo>(find.byType(AppLogo).first);
    expect(topbarLogo.shadowed, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'T19 Alur Daftar -> 3 pill kelas sejajar 1 baris -> Kembali -> submit profil baru',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues(<String, Object>{});
    final AppController controller = AppController();
    await tester.runAsync(() => controller.init());
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider<AppController>.value(
        value: controller,
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const OnboardingPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Daftar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Daftar'));
    await tester.pumpAndSettle();

    // 3 pill kelas berada dalam 1 baris horisontal (y sama).
    final double y10 = tester.getCenter(find.text('Kelas 10')).dy;
    final double y11 = tester.getCenter(find.text('Kelas 11')).dy;
    final double y12 = tester.getCenter(find.text('Kelas 12')).dy;
    expect((y10 - y11).abs(), lessThan(1.0));
    expect((y11 - y12).abs(), lessThan(1.0));

    // Tombol kembali membawa balik ke Auth Gate.
    await tester.tap(find.bySemanticsLabel('Kembali'));
    await tester.pumpAndSettle();
    expect(find.text('Lanjutkan sebagai Tamu'), findsOneWidget);

    // Masuk lagi ke Daftar dan simpan profil siswa.
    await tester.ensureVisible(find.text('Daftar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Daftar'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nama lengkap'),
      'Raka Pratama',
    );
    await tester.tap(find.text('Kelas 11'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mulai Belajar'));
    await tester.pumpAndSettle();

    expect(controller.profile?.name, 'Raka Pratama');
    expect(controller.profile?.className, 'SMA Kelas 11');
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'T19 Auth Gate & Form Daftar responsif tanpa overflow di 360x640, 640x360, & textScale 1.4x',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final AppController controller = AppController();
    await tester.runAsync(() => controller.init());
    addTearDown(controller.dispose);

    for (final Size size in const <Size>[
      Size(360, 640),
      Size(390, 844),
      Size(640, 360),
    ]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(
        ChangeNotifierProvider<AppController>.value(
          value: controller,
          child: MaterialApp(
            theme: AppTheme.light(),
            builder: (BuildContext ctx, Widget? child) => MediaQuery(
              data: MediaQuery.of(ctx).copyWith(
                textScaler: const TextScaler.linear(1.4),
              ),
              child: child!,
            ),
            home: OnboardingPage(key: ValueKey<Size>(size)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.ensureVisible(find.text('Daftar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Daftar'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    tester.view.reset();
  });
}
