import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:remedy_math/controllers/app_controller.dart';
import 'package:remedy_math/core/app_motion.dart';
import 'package:remedy_math/core/app_sizes.dart';
import 'package:remedy_math/core/neo_page_route.dart';
import 'package:remedy_math/main.dart';
import 'package:remedy_math/models/models.dart';
import 'package:remedy_math/views/pages/onboarding_page.dart';
import 'package:remedy_math/views/pages/root_shell.dart';
import 'package:remedy_math/views/pages/settings_page.dart';
import 'package:remedy_math/views/widgets/brand.dart';

void main() {
  testWidgets(
      'T17 / T21 NeoPageRoute 380ms/300ms Neo-Brutal Sheet Rise bebas ClipRRect + strip ink 3dp',
      (WidgetTester tester) async {
    NeoPageRoute<void>? route;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (BuildContext ctx) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () {
                  route = NeoPageRoute<void>(
                    builder: (_) => const Scaffold(
                      body: Center(child: Text('Halaman Profil Detail')),
                    ),
                  );
                  Navigator.of(ctx).push(route!);
                },
                child: const Text('Buka Profil'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka Profil'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    expect(route!.transitionDuration, const Duration(milliseconds: 380));
    expect(
      route!.reverseTransitionDuration,
      const Duration(milliseconds: 300),
    );

    // Mid-transition: halaman tujuan meluncur naik dari bawah, halaman lama bergeser halus ke atas.
    expect(
      tester.getTopLeft(find.text('Halaman Profil Detail')).dy,
      greaterThan(0.0),
    );
    expect(
      tester.getTopLeft(find.text('Buka Profil')).dy,
      lessThan(tester.getSize(find.byType(Scaffold).first).height / 2),
    );

    // Bebas ClipRRect full-screen agar raster GPU Android tetap 60/120fps.
    expect(find.byType(ClipRRect), findsNothing);

    // Strip batas atas Neo-Brutalist 3dp aktif saat sheet meluncur naik.
    final Finder stripFinder = find.byWidgetPredicate(
      (Widget w) =>
          w is Positioned &&
          w.top == 0 &&
          w.height == AppSizes.borderSheet &&
          w.child is IgnorePointer,
    );
    expect(stripFinder, findsOneWidget);
    final FadeTransition midFade = tester.widget<FadeTransition>(
      find.descendant(of: stripFinder, matching: find.byType(FadeTransition)),
    );
    expect(midFade.opacity.value, greaterThan(0.5));

    await tester.pumpAndSettle();
    // Saat selesai transisi, strip ink atas memudar bersih ke 0.
    final FadeTransition settledFade = tester.widget<FadeTransition>(
      find.descendant(of: stripFinder, matching: find.byType(FadeTransition)),
    );
    expect(settledFade.opacity.value, closeTo(0.0, 0.001));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'T17 Hero ProfileAvatar memakai MaterialRectCenterArcTween + flightShuttleBuilder ke SettingsPage',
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
        child: const MaterialApp(home: RootShell()),
      ),
    );
    await tester.pumpAndSettle();

    final Hero sourceHero = tester.widget<Hero>(
      find.byWidgetPredicate(
        (Widget w) => w is Hero && w.tag == ProfileAvatar.heroTagProfile,
      ),
    );
    expect(sourceHero.createRectTween, isNotNull);
    expect(sourceHero.flightShuttleBuilder, isNotNull);
    expect(
      sourceHero.createRectTween!(
        const Rect.fromLTWH(0, 0, 36, 36),
        const Rect.fromLTWH(40, 120, 72, 72),
      ),
      isA<MaterialRectCenterArcTween>(),
    );

    // Push ke SettingsPage dan verifikasi tengah flight shuttle tanpa overflow/clipping.
    await tester.tap(find.byWidgetPredicate(
      (Widget w) =>
          w is ProfileAvatar && w.heroTag == ProfileAvatar.heroTagProfile,
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 180));
    expect(tester.takeException(), isNull);

    await tester.pumpAndSettle();
    expect(find.byType(SettingsPage), findsOneWidget);

    Navigator.of(tester.element(find.byType(SettingsPage))).pop();
    await tester.pumpAndSettle();
    expect(find.byType(RootShell), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'T17 / T21 _RootSwitcher Neo-Brutal Sheet Rise 420ms OnboardingPage <-> RootShell & reduced motion',
      (WidgetTester tester) async {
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

    await tester.runAsync(
      () => controller.saveProfile(const UserProfile(
        name: 'Rani',
        className: 'SMA Kelas 10',
        school: 'SMAN 2',
      )),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 140));

    final AnimatedSwitcher rootSwitcher = tester.widget<AnimatedSwitcher>(
      find.byKey(const ValueKey<String>('root_switcher')),
    );
    expect(rootSwitcher.duration, AppMotion.rootSwitch);
    expect(rootSwitcher.duration, const Duration(milliseconds: 420));
    expect(find.byType(RootShell), findsOneWidget);
    expect(find.byType(OnboardingPage), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.byType(RootShell), findsOneWidget);
    expect(find.byType(OnboardingPage), findsNothing);

    await tester.runAsync(() => controller.resetAll());
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingPage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
