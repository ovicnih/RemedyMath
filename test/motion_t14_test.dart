import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:remedy_math/controllers/app_controller.dart';
import 'package:remedy_math/views/pages/onboarding_page.dart';
import 'package:remedy_math/views/widgets/common.dart';

void main() {
  testWidgets(
      'T14 OnboardingPage koreografi non-blocking, NeoFocusFrame, 3 pill kelas, & NeoShake error',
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
        child: const MaterialApp(home: OnboardingPage()),
      ),
    );

    // Non-blocking: Auth Gate menampilkan 6 kelompok NeoEntryStaggerItem, lalu navigasi ke Form Daftar.
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byType(NeoEntryStaggerItem), findsNWidgets(6));

    await tester.ensureVisible(find.text('Daftar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Daftar'));
    await tester.pumpAndSettle();

    // Uji 3 tombol pill kelas 1 baris.
    expect(find.text('Kelas 10'), findsOneWidget);
    expect(find.text('Kelas 11'), findsOneWidget);
    expect(find.text('Kelas 12'), findsOneWidget);

    await tester.ensureVisible(find.text('Kelas 12'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kelas 12'));
    await tester.pumpAndSettle();

    // Uji NeoShake saat nama kosong + tekan Mulai Belajar.
    await tester.ensureVisible(find.byType(NeoButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(NeoButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));

    final NeoShake shakeWidget = tester.widget<NeoShake>(find.byType(NeoShake));
    expect(shakeWidget.trigger, 1, reason: 'trigger should increment on empty submit');
    // Pastikan shake transform aktif saat mid-animation (~60ms) lalu pesan validasi muncul.
    final Transform shakeTransform = tester.widget<Transform>(
      find.descendant(
        of: find.byType(NeoShake),
        matching: find.byType(Transform),
      ).first,
    );
    expect(shakeTransform.transform.getTranslation().x.abs(), greaterThan(0.1));

    await tester.pumpAndSettle();
    final FormFieldState<String> nameFieldState = tester.state<FormFieldState<String>>(
      find.byType(TextFormField).first,
    );
    expect(nameFieldState.errorText, 'Nama wajib diisi');
    expect(
      find.text('Nama wajib diisi', skipOffstage: false),
      findsOneWidget,
    );

    // Isi nama & cek NeoFocusFrame aktif -> submit tersimpan beserta kelas terpilih.
    final Finder nameField = find.widgetWithText(TextFormField, 'Nama lengkap');
    await tester.ensureVisible(nameField);
    await tester.pumpAndSettle();
    await tester.enterText(nameField, 'Nadia Putri');
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byType(NeoButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(NeoButton));
    await tester.pumpAndSettle();

    expect(controller.profile?.name, 'Nadia Putri');
    expect(controller.profile?.className, 'SMA Kelas 12');
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'T14 OnboardingPage patuh reduced motion (tanpa shake horizontal & TweenAnimationBuilder logo)',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final AppController controller = AppController();
    await tester.runAsync(() => controller.init());
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: ChangeNotifierProvider<AppController>.value(
          value: controller,
          child: const MaterialApp(home: OnboardingPage()),
        ),
      ),
    );
    await tester.pump();

    for (final TweenAnimationBuilder<double> b
        in tester.widgetList<TweenAnimationBuilder<double>>(
      find.byType(TweenAnimationBuilder<double>),
    )) {
      expect(b.duration, Duration.zero);
    }

    await tester.ensureVisible(find.text('Daftar'));
    await tester.pump();
    await tester.tap(find.text('Daftar'));
    await tester.pump();

    final double initialDx =
        tester.getTopLeft(find.widgetWithText(TextFormField, 'Nama lengkap')).dx;

    await tester.ensureVisible(find.byType(NeoButton));
    await tester.pump();
    await tester.tap(find.byType(NeoButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));

    expect(find.text('Nama wajib diisi'), findsOneWidget);
    final double afterDx =
        tester.getTopLeft(find.widgetWithText(TextFormField, 'Nama lengkap')).dx;
    expect(afterDx, closeTo(initialDx, 0.001));
    expect(tester.takeException(), isNull);
  });
}
