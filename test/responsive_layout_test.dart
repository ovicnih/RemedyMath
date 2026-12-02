import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:remedy_math/controllers/app_controller.dart';
import 'package:remedy_math/core/app_theme.dart';
import 'package:remedy_math/models/models.dart';
import 'package:remedy_math/services/local_storage_service.dart';
import 'package:remedy_math/views/pages/crop_page.dart';
import 'package:remedy_math/views/pages/dashboard_page.dart';
import 'package:remedy_math/views/pages/diagnosis_result_page.dart';
import 'package:remedy_math/views/pages/diagnostic_page.dart';
import 'package:remedy_math/views/pages/onboarding_page.dart';
import 'package:remedy_math/views/pages/progress_page.dart';
import 'package:remedy_math/views/pages/quiz_page.dart';
import 'package:remedy_math/views/pages/remedial_page.dart';
import 'package:remedy_math/views/pages/remedial_tab_page.dart';
import 'package:remedy_math/views/pages/review_page.dart';
import 'package:remedy_math/views/pages/settings_page.dart';

Uint8List _samplePng() {
  final img.Image pic = img.Image(width: 120, height: 120);
  img.fill(pic, color: img.ColorRgb8(226, 241, 109));
  return Uint8List.fromList(img.encodePng(pic));
}

Future<AppController> _makeController() async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final LocalStorageService storage = LocalStorageService();
  final AppController controller = AppController(storage: storage);
  await controller.init();
  await controller.saveProfile(const UserProfile(
    name: 'Nadia Putri',
    className: 'SMA Kelas 10',
    school: 'SMAN 1 Bandung',
  ));
  return controller;
}

void main() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id');

  const List<Size> viewports = <Size>[
    Size(360, 640),
    Size(360, 800),
    Size(412, 915),
    Size(640, 360),
  ];

  final Uint8List pngBytes = _samplePng();

  for (final Size size in viewports) {
    final String label = '${size.width.toInt()}x${size.height.toInt()}';

    testWidgets('5.8/9.5 layout responsif tanpa overflow pada $label',
        (WidgetTester tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final AppController controller =
          (await tester.runAsync(_makeController))!;
      addTearDown(controller.dispose);

      final List<Widget> pages = <Widget>[
        const OnboardingPage(),
        const DashboardPage(),
        const DiagnosticPage(),
        const RemedialTabPage(),
        const ProgressPage(),
        const SettingsPage(),
        CropPage(rawBytes: pngBytes),
      ];

      for (final Widget page in pages) {
        await tester.pumpWidget(
          ChangeNotifierProvider<AppController>.value(
            value: controller,
            child: MaterialApp(
              theme: AppTheme.light(),
              home: page,
            ),
          ),
        );
        await tester.pump();
        expect(
          tester.takeException(),
          isNull,
          reason: '${page.runtimeType} tidak boleh overflow pada $label',
        );
      }
    });
  }

  testWidgets('Dynamic Type 1.4x tidak overflow di DashboardPage (360x800)',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final AppController controller =
        (await tester.runAsync(_makeController))!;
    addTearDown(controller.dispose);

    // Skenario empty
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
          home: const DashboardPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Skenario populated
    await tester.runAsync(() async {
      await controller.submitDiagnostic(
        List<int?>.filled(controller.content.diagnosticQuestions.length, 0),
      );
      await controller.markStudied('n_operasi_bilangan');
      await controller.submitPostTest('n_operasi_bilangan', <int?>[0, 0, 0]);
    });
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'T08 Dynamic Type 1.4x & disableAnimations tidak overflow di seluruh layar',
      (WidgetTester tester) async {
    Future<void> pumpAccessiblePage(Widget page, Size size) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;

      final AppController controller =
          (await tester.runAsync(_makeController))!;
      await tester.runAsync(() async {
        await controller.submitDiagnostic(
          List<int?>.filled(controller.content.diagnosticQuestions.length, 0),
        );
        await controller.markStudied('n_operasi_bilangan');
        await controller.submitPostTest('n_operasi_bilangan', <int?>[0, 0, 0]);
      });

      final List<Widget> allPages = <Widget>[
        const OnboardingPage(),
        const DashboardPage(),
        const DiagnosticPage(),
        const RemedialTabPage(),
        const RemedialPage(nodeId: 'n_operasi_bilangan'),
        const DiagnosisResultPage(),
        const ReviewPage(),
        const ProgressPage(),
        QuizPage(
          title: 'Tes Diagnostik',
          badge: '15 soal',
          questions: controller.content.diagnosticQuestions,
          duration: const Duration(minutes: 20),
        ),
        const SettingsPage(),
        CropPage(rawBytes: pngBytes),
      ];

      for (final Widget target in allPages) {
        await tester.pumpWidget(
          ChangeNotifierProvider<AppController>.value(
            value: controller,
            child: MaterialApp(
              theme: AppTheme.light(),
              builder: (BuildContext ctx, Widget? child) => MediaQuery(
                data: MediaQuery.of(ctx).copyWith(
                  textScaler: const TextScaler.linear(1.4),
                  disableAnimations: true,
                ),
                child: child!,
              ),
              home: target,
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        expect(
          tester.takeException(),
          isNull,
          reason:
              '${target.runtimeType} overflow pada ${size.width.toInt()}x${size.height.toInt()} (1.4x, disableAnimations)',
        );
      }

      // Unmount halaman yang memiliki timer internal sebelum teardown.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      controller.dispose();
    }

    addTearDown(tester.view.reset);
    await pumpAccessiblePage(const SizedBox.shrink(), const Size(360, 800));

    // Verifikasi ulang layar-layar utama pada viewport terkecil 360x640 (1.4x).
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    final AppController compactCtrl =
        (await tester.runAsync(_makeController))!;
    addTearDown(compactCtrl.dispose);

    final List<Widget> compactPages = <Widget>[
      const DashboardPage(),
      const SettingsPage(),
      CropPage(rawBytes: pngBytes),
      QuizPage(
        title: 'Tes Diagnostik',
        badge: '15 soal',
        questions: compactCtrl.content.diagnosticQuestions,
        duration: const Duration(minutes: 20),
      ),
    ];
    for (final Widget target in compactPages) {
      await tester.pumpWidget(
        ChangeNotifierProvider<AppController>.value(
          value: compactCtrl,
          child: MaterialApp(
            theme: AppTheme.light(),
            builder: (BuildContext ctx, Widget? child) => MediaQuery(
              data: MediaQuery.of(ctx).copyWith(
                textScaler: const TextScaler.linear(1.4),
                disableAnimations: true,
              ),
              child: child!,
            ),
            home: target,
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(
        tester.takeException(),
        isNull,
        reason:
            '${target.runtimeType} overflow pada 360x640 (1.4x, disableAnimations)',
      );
    }
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
