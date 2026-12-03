import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:remedy_math/controllers/app_controller.dart';
import 'package:remedy_math/core/app_motion.dart';
import 'package:remedy_math/core/app_sizes.dart';
import 'package:remedy_math/core/app_theme.dart';
import 'package:remedy_math/main.dart';
import 'package:remedy_math/models/models.dart';
import 'package:remedy_math/views/pages/onboarding_page.dart';
import 'package:remedy_math/views/pages/root_shell.dart';
import 'package:remedy_math/views/widgets/common.dart';

void main() {
  testWidgets(
      'T20 User Baru (Splash -> Auth Gate): Brand Stamp, Sheet Rise 28dp/3dp, & Stagger tanpa duplikasi lockup',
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

    // Fase 1 (400ms): Splash Ink + math grid + tagline tampil; sheet masih di bawah layar.
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(NeoSplashBrandLockup), findsOneWidget);
    expect(find.text('Kalibrasi prasyarat aljabar adaptif'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (Widget w) => w is CustomPaint && w.painter is MathGridPainter,
      ),
      findsOneWidget,
    );
    expect(
      tester.getTopLeft(find.byType(NeoSheetGripBar)).dy,
      greaterThan(800.0),
    );

    // Fase 2 (1650ms): Header glide + Neo-Brutal Sheet naik dengan outline 3dp & radius 28dp.
    await tester.pump(const Duration(milliseconds: 1250));
    expect(
      find.byWidgetPredicate(
        (Widget w) =>
            w is CustomPaint &&
            w.foregroundPainter is NeoSheetEdgePainter &&
            (w.foregroundPainter! as NeoSheetEdgePainter).borderWidth ==
                AppSizes.borderSheet &&
            (w.foregroundPainter! as NeoSheetEdgePainter).radius ==
                AppSizes.radiusSheet,
      ),
      findsOneWidget,
    );
    final double midGripDy = tester.getTopLeft(find.byType(NeoSheetGripBar)).dy;
    expect(midGripDy, greaterThan(124.0));
    expect(midGripDy, lessThan(800.0));

    // Selesai: 1 lockup header di atas sheet (tanpa duplikasi di dalam sheet), CTAs siap ketuk.
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingPage), findsOneWidget);
    expect(find.byType(AppLogo), findsOneWidget);
    expect(find.byType(NeoSplashBrandLockup), findsOneWidget);
    expect(find.byType(NeoSheetGripBar), findsOneWidget);
    expect(
      tester.getTopLeft(find.byType(NeoSheetGripBar)).dy,
      closeTo(134.0, 6.0),
    );

    // Ketuk Lanjutkan sebagai Tamu -> Form Siapkan profil belajarmu -> Kembali tetap bersih.
    await tester.tap(find.text('Lanjutkan sebagai Tamu'));
    await tester.pumpAndSettle();
    expect(find.text('Siapkan profil belajarmu'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Kembali'));
    await tester.pumpAndSettle();
    expect(find.byType(AppLogo), findsOneWidget);
    expect(find.text('Lanjutkan sebagai Tamu'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'T20 User Lama (Splash -> Beranda Asli): Full Sheet Rise lalu melepas splash total ke RootShell',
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
        child: const RemedyMathApp(),
      ),
    );

    // Fase 1 (400ms): Splash Ink + tagline di tengah; sheet Beranda masih di bawah layar.
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(EntryDashSplashGate), findsOneWidget);
    expect(find.byType(NeoSplashBrandLockup), findsOneWidget);
    expect(find.text('Kalibrasi prasyarat aljabar adaptif'), findsOneWidget);
    expect(tester.getTopLeft(find.byType(RootShell)).dy, greaterThan(800.0));

    // Fase 2 (1600ms): Full-Height Sheet naik menutupi splash membawa Beranda.
    await tester.pump(const Duration(milliseconds: 1200));
    expect(
      find.byWidgetPredicate(
        (Widget w) =>
            w is CustomPaint &&
            w.foregroundPainter is NeoSheetEdgePainter &&
            (w.foregroundPainter! as NeoSheetEdgePainter).borderWidth ==
                AppSizes.borderSheet,
      ),
      findsOneWidget,
    );
    final double midRootDy = tester.getTopLeft(find.byType(RootShell)).dy;
    expect(midRootDy, greaterThan(0.0));
    expect(midRootDy, lessThan(800.0));

    // Selesai: splash dilepas total -> 100% Beranda asli tanpa header/grid/outline splash.
    await tester.pumpAndSettle();
    expect(find.byType(RootShell), findsOneWidget);
    expect(find.text('Halo, Nadia'), findsOneWidget);
    expect(find.byType(NeoSplashBrandLockup), findsNothing);
    expect(find.text('Kalibrasi prasyarat aljabar adaptif'), findsNothing);
    expect(
      find.byWidgetPredicate(
        (Widget w) => w is CustomPaint && w.painter is MathGridPainter,
      ),
      findsNothing,
    );
    expect(
      find.byWidgetPredicate(
        (Widget w) =>
            w is CustomPaint && w.foregroundPainter is NeoSheetEdgePainter,
      ),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'T20 Reduced motion (disableAnimations): langsung ke tujuan tanpa splash maupun animasi sheet',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final AppController controller = AppController();
    await tester.runAsync(() async {
      await controller.init();
      await controller.saveProfile(const UserProfile(
        name: 'Bima Sakti',
        className: 'SMA Kelas 11',
        school: 'SMAN 2',
      ));
    });
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: ChangeNotifierProvider<AppController>.value(
          value: controller,
          child: const RemedyMathApp(),
        ),
      ),
    );
    await tester.pump();

    expect(AppMotion.entryAuthTotal, const Duration(milliseconds: 3750));
    expect(AppMotion.entryDashTotal, const Duration(milliseconds: 2950));
    expect(find.byType(RootShell), findsOneWidget);
    expect(find.text('Halo, Bima'), findsOneWidget);
    expect(find.byType(NeoSplashBrandLockup), findsNothing);
    expect(
      find.byWidgetPredicate(
        (Widget w) =>
            w is CustomPaint && w.foregroundPainter is NeoSheetEdgePainter,
      ),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'T20 Auth Gate (playEntrySplash) & EntryDashSplashGate responsif tanpa overflow di 360x640, 390x844, 640x360, & textScale 1.4x',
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
            home: OnboardingPage(
              key: ValueKey<Size>(size),
              playEntrySplash: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Lanjutkan sebagai Tamu'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.ensureVisible(find.text('Daftar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Daftar'));
      await tester.pumpAndSettle();
      expect(find.text('Siapkan profil belajarmu'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }

    tester.view.reset();
  });

  testWidgets(
      'T20 Regresi Daftar -> Beranda: Form Daftar tidak reset ke splash gelap & RootShell mendarat tanpa remount',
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

    await tester.tap(find.text('Lanjutkan sebagai Tamu'));
    await tester.pumpAndSettle();
    expect(find.text('Siapkan profil belajarmu'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nama lengkap'),
      'Nadia Putri',
    );
    await tester.runAsync(() async {});
    await tester.tap(find.text('Mulai Belajar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 160));

    // Form Daftar tetap tampil di layar belakang (tidak ter-reset ke Auth Gate gelap!).
    expect(find.text('Siapkan profil belajarmu'), findsOneWidget);
    expect(find.byType(NeoSplashBrandLockup), findsNothing);
    expect(
      find.byWidgetPredicate(
        (Widget w) => w is CustomPaint && w.painter is MathGridPainter,
      ),
      findsNothing,
    );

    // Beranda (RootShell) naik dari bawah membawa NeoSheetSurface ber-outline 3dp.
    expect(tester.getTopLeft(find.byType(RootShell)).dy, greaterThan(0.0));
    expect(
      find.byWidgetPredicate(
        (Widget w) =>
            w is CustomPaint && w.foregroundPainter is NeoSheetEdgePainter,
      ),
      findsOneWidget,
    );

    await tester.pump(const Duration(milliseconds: 300));
    final Element midRootElement = tester.element(find.byType(RootShell));

    await tester.pumpAndSettle();
    final Element settledRootElement = tester.element(find.byType(RootShell));
    expect(identical(midRootElement, settledRootElement), isTrue);
    expect(tester.getTopLeft(find.byType(RootShell)).dy, closeTo(0.0, 0.01));
    expect(
      find.byWidgetPredicate(
        (Widget w) =>
            w is CustomPaint && w.foregroundPainter is NeoSheetEdgePainter,
      ),
      findsNothing,
    );
    expect(find.text('Siapkan profil belajarmu'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
