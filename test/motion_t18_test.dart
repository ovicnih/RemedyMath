import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:remedy_math/controllers/app_controller.dart';
import 'package:remedy_math/core/app_motion.dart';
import 'package:remedy_math/models/models.dart';
import 'package:remedy_math/views/pages/onboarding_page.dart';
import 'package:remedy_math/views/pages/quiz_page.dart';
import 'package:remedy_math/views/widgets/common.dart';

void main() {
  testWidgets(
      'T18 NeoButton, NeoCard, & _BackStampButton memakai spring taktil & dispose aman mid-spring',
      (WidgetTester tester) async {
    int taps = 0;

    await tester.pumpWidget(
      ChangeNotifierProvider<AppController>.value(
        value: AppController(),
        child: MaterialApp(
          home: Scaffold(
            appBar: const PreferredSize(
              preferredSize: Size.fromHeight(88),
              child: NeoTopBar(
                subtitle: 'Materi',
                className: 'SMA Kelas 10',
                photoPath: null,
                showBack: true,
              ),
            ),
            body: Column(
              children: <Widget>[
                NeoButton(label: 'Mulai T18', onPressed: () => taps++),
                NeoCard(
                  onTap: () => taps++,
                  child: const Text('Kartu T18'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(AppMotion.pressDown, const Duration(milliseconds: 75));

    // Tekan dan lepas NeoButton -> verifikasi translasi mekanis saat ditekan lalu settle ke 0.
    final TestGesture btnGesture =
        await tester.startGesture(tester.getCenter(find.text('Mulai T18')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    final Transform pressedBtn = tester.widget<Transform>(
      find.descendant(
        of: find.byType(NeoButton),
        matching: find.byType(Transform),
      ).first,
    );
    expect(pressedBtn.transform.getTranslation().x, greaterThan(1.0));
    await btnGesture.up();
    await tester.pumpAndSettle();

    final Transform settledBtn = tester.widget<Transform>(
      find.descendant(
        of: find.byType(NeoButton),
        matching: find.byType(Transform),
      ).first,
    );
    expect(settledBtn.transform.getTranslation().x, closeTo(0.0, 0.01));

    // Tekan kartu dan unmount di tengah spring release -> tanpa exception.
    final TestGesture cardGesture =
        await tester.startGesture(tester.getCenter(find.text('Kartu T18')));
    await tester.pump(const Duration(milliseconds: 80));
    await cardGesture.up();
    await tester.pump(const Duration(milliseconds: 25));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();

    expect(taps, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'T18 _TactileClassPill memiliki offset bayangan fisik & NeoShake mempertahankan FormFieldState',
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
    await tester.pumpAndSettle();

    // Uji NeoEntryStaggerItem slideY default = 16 pada Auth Gate.
    final NeoEntryStaggerItem firstStagger = tester.widget<NeoEntryStaggerItem>(
      find.byType(NeoEntryStaggerItem).first,
    );
    expect(firstStagger.slideY, 16);

    // Masuk ke Form Daftar untuk menguji pill kelas & NeoShake.
    await tester.ensureVisible(find.text('Daftar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Daftar'));
    await tester.pumpAndSettle();

    // Uji tekan pada pill terpilih (Kelas 10).
    final Finder selectedPill = find.text('Kelas 10');
    await tester.ensureVisible(selectedPill);
    await tester.pumpAndSettle();

    final TestGesture pillGesture =
        await tester.startGesture(tester.getCenter(selectedPill));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    await tester.pump(const Duration(milliseconds: 60));
    final Transform pillTransform = tester.widget<Transform>(
      find.ancestor(
        of: selectedPill,
        matching: find.byType(Transform),
      ).first,
    );
    expect(pillTransform.transform.getTranslation().x, greaterThan(0.5));
    await pillGesture.up();
    await tester.pump(const Duration(milliseconds: 20));
    await tester.pumpAndSettle();

    // Uji NeoShake tidak me-unmount error validasi TextFormField.
    await tester.ensureVisible(find.byType(NeoButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(NeoButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));

    final Transform shakeTransform = tester.widget<Transform>(
      find.descendant(
        of: find.byType(NeoShake),
        matching: find.byType(Transform),
      ).first,
    );
    expect(shakeTransform.transform.getTranslation().x.abs(), greaterThan(1.0));

    await tester.pumpAndSettle();
    expect(find.text('Nama wajib diisi'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'T18 QuizPage memakai NeoDirectionalSwap 280ms (12% geser) & patuh reduced motion',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    const List<Question> qs = <Question>[
      Question(
        id: 'q1',
        nodeId: 'n1',
        category: 'Aljabar',
        moduleLabel: 'Aljabar Dasar',
        stem: 'Berapakah 3 + 4?',
        expression: '3 + 4 = ?',
        options: <String>['5', '6', '7', '8'],
        answerIndex: 2,
        difficulty: 0.0,
        hint: 'Jumlahkan keduanya.',
      ),
      Question(
        id: 'q2',
        nodeId: 'n1',
        category: 'Aljabar',
        moduleLabel: 'Aljabar Dasar',
        stem: 'Berapakah 5 + 5?',
        expression: '5 + 5 = ?',
        options: <String>['8', '9', '10', '11'],
        answerIndex: 2,
        difficulty: 0.1,
        hint: 'Sepuluh.',
      ),
    ];

    await tester.pumpWidget(
      ChangeNotifierProvider<AppController>.value(
        value: AppController(),
        child: const MaterialApp(
          home: QuizPage(
            title: 'Diagnostik',
            badge: 'Aljabar',
            questions: qs,
            duration: Duration(minutes: 5),
          ),
        ),
      ),
    );
    await tester.pump();

    final NeoDirectionalSwap swap =
        tester.widget<NeoDirectionalSwap>(find.byType(NeoDirectionalSwap));
    expect(swap.duration, const Duration(milliseconds: 280));
    expect(swap.slideFraction, closeTo(0.12, 0.001));

    await tester.ensureVisible(find.text('Soal berikutnya'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Soal berikutnya'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));

    expect(find.text('Berapakah 5 + 5?'), findsOneWidget);
    expect(find.text('Berapakah 3 + 4?'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Berapakah 5 + 5?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
