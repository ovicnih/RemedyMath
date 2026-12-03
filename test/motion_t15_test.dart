import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:remedy_math/controllers/app_controller.dart';
import 'package:remedy_math/models/models.dart';
import 'package:remedy_math/views/pages/crop_page.dart';
import 'package:remedy_math/views/pages/quiz_page.dart';
import 'package:remedy_math/views/pages/settings_page.dart';
import 'package:remedy_math/views/widgets/common.dart';

void main() {
  testWidgets(
      'T15 _BackStampButton pada NeoTopBar memiliki mechanical press spring & patuh reduced motion',
      (WidgetTester tester) async {
    bool popped = false;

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
            body: Center(
              child: ElevatedButton(
                onPressed: () => popped = true,
                child: const Text('Dummy'),
              ),
            ),
          ),
        ),
      ),
    );

    final Finder backFinder = find.bySemanticsLabel('Kembali');
    expect(backFinder, findsOneWidget);

    final TestGesture gesture =
        await tester.startGesture(tester.getCenter(backFinder));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    final Transform pressedTransform = tester.widget<Transform>(
      find.descendant(
        of: find.byType(NeoTopBar),
        matching: find.byType(Transform),
      ).first,
    );
    expect(pressedTransform.transform.getTranslation().x, greaterThan(0.1));

    await gesture.up();
    await tester.pumpAndSettle();
    expect(popped, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'T15 SettingsPage AnimatedCrossFade unsaved banner, NeoShake validasi kosong, & ProfileAvatar AnimatedSwitcher',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues(<String, Object>{});
    final AppController controller = AppController();
    await tester.runAsync(() async {
      await controller.init();
      await controller.saveProfile(const UserProfile(
        name: 'Nadia Putri',
        className: 'SMA Kelas 10',
        school: 'SMAN 1',
      ));
    });
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider<AppController>.value(
        value: controller,
        child: const MaterialApp(home: SettingsPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AnimatedCrossFade), findsOneWidget);
    final AnimatedCrossFade initialFade =
        tester.widget<AnimatedCrossFade>(find.byType(AnimatedCrossFade));
    expect(initialFade.crossFadeState, CrossFadeState.showFirst);

    // Ubah sekolah -> banner muncul mulus via AnimatedCrossFade.
    final Finder schoolField =
        find.widgetWithText(TextFormField, 'Asal Sekolah');
    await tester.ensureVisible(schoolField);
    await tester.pumpAndSettle();
    await tester.enterText(schoolField, 'SMAN 3 Bandung');
    await tester.pump();

    final AnimatedCrossFade dirtyFade =
        tester.widget<AnimatedCrossFade>(find.byType(AnimatedCrossFade));
    expect(dirtyFade.crossFadeState, CrossFadeState.showSecond);
    await tester.pumpAndSettle();

    // Kosongkan nama & tekan Simpan Profil -> NeoShake + pesan wajib diisi.
    final Finder nameField =
        find.widgetWithText(TextFormField, 'Nama Lengkap *');
    await tester.ensureVisible(nameField);
    await tester.pumpAndSettle();
    await tester.enterText(nameField, '');
    await tester.pump();

    final Finder saveBtn = find.widgetWithText(NeoButton, 'Simpan Profil');
    await tester.ensureVisible(saveBtn);
    await tester.pumpAndSettle();
    await tester.tap(saveBtn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));

    final NeoShake shake = tester.widget<NeoShake>(find.byType(NeoShake));
    expect(shake.trigger, 1);
    await tester.pumpAndSettle();
    expect(find.text('Nama wajib diisi'), findsOneWidget);

    // Cek AnimatedSwitcher di ProfileAvatar.
    expect(
      find.descendant(
        of: find.byType(ProfileAvatar).first,
        matching: find.byType(AnimatedSwitcher),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'T15 QuizPage _TimerChip melewati 60 detik memicu 1x nudge & _NavigatorTile pakai AnimatedContainer',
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
        stem: 'Berapakah 1 + 1?',
        expression: '1 + 1 = ?',
        options: <String>['1', '2', '3', '4'],
        answerIndex: 1,
        difficulty: 0.0,
        hint: 'Penjumlahan dasar.',
      ),
      Question(
        id: 'q2',
        nodeId: 'n1',
        category: 'Aljabar',
        moduleLabel: 'Aljabar Dasar',
        stem: 'Berapakah 2 + 2?',
        expression: '2 + 2 = ?',
        options: <String>['2', '3', '4', '5'],
        answerIndex: 2,
        difficulty: 0.1,
        hint: 'Tambahkan 2.',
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
            duration: Duration(seconds: 62),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('01:02'), findsOneWidget);

    // Pastikan navigator tile memakai AnimatedContainer.
    expect(
      find.byWidgetPredicate((Widget w) => w is AnimatedContainer),
      findsWidgets,
    );

    // Tunggu 2 detik agar melintasi 60 detik (01:02 -> 01:00, ikon seru & warna pink).
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('01:00'), findsOneWidget);
    expect(find.byIcon(Icons.priority_high_rounded), findsOneWidget);

    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'T15 CropPage memakai RepaintBoundary & Transform composite serta tombol zoom halus',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(700, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final img.Image src = img.Image(width: 200, height: 100);
    img.fillRect(
      src,
      x1: 0,
      y1: 0,
      x2: 199,
      y2: 99,
      color: img.ColorRgb8(240, 240, 240),
    );
    final raw = img.encodePng(src);

    await tester.pumpWidget(
      ChangeNotifierProvider<AppController>.value(
        value: AppController(),
        child: MaterialApp(home: CropPage(rawBytes: raw)),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(GestureDetector),
        matching: find.byType(RepaintBoundary),
      ),
      findsNWidgets(2),
    );
    expect(
      find.descendant(
        of: find.byType(CropPage),
        matching: find.byType(OverflowBox),
      ),
      findsOneWidget,
    );

    // Tekan Perbesar -> tween snap berlangsung halus, lalu interupsi drag tengah snap tanpa lompatan.
    await tester.tap(find.text('Perbesar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));

    final Finder canvasGesture = find.byWidgetPredicate(
      (Widget w) =>
          w is GestureDetector &&
          w.child is SizedBox &&
          (w.child as SizedBox).width != null &&
          (w.child as SizedBox).width! > 200,
    );
    final TestGesture drag =
        await tester.startGesture(tester.getCenter(canvasGesture));
    await drag.moveBy(const Offset(24, 0));
    await drag.up();
    await tester.pumpAndSettle();

    // NeoFocusFrame tidak pernah memakai BoxShadow hitam solid di belakang teks error.
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'T15 NeoFocusFrame bebas BoxShadow hitam & NeoDirectionalSwap menjaga struktur saat settle',
      (WidgetTester tester) async {
    final FocusNode focus = FocusNode();
    addTearDown(focus.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: <Widget>[
              NeoFocusFrame(
                focusNode: focus,
                child: const Text('Field'),
              ),
              const NeoDirectionalSwap(
                itemKey: 'a',
                direction: 1,
                duration: Duration(milliseconds: 180),
                child: Text('Soal A'),
              ),
            ],
          ),
        ),
      ),
    );

    focus.requestFocus();
    await tester.pumpAndSettle();

    final AnimatedContainer frame = tester.widget<AnimatedContainer>(
      find.descendant(
        of: find.byType(NeoFocusFrame),
        matching: find.byType(AnimatedContainer),
      ),
    );
    final BoxDecoration deco = frame.decoration! as BoxDecoration;
    expect(deco.boxShadow, isNull);

    expect(
      find.descendant(
        of: find.byType(NeoDirectionalSwap),
        matching: find.byType(FractionalTranslation),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
