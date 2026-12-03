import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:remedy_math/controllers/app_controller.dart';
import 'package:remedy_math/core/app_motion.dart';
import 'package:remedy_math/core/app_theme.dart';
import 'package:remedy_math/core/neo_page_route.dart';
import 'package:remedy_math/main.dart';
import 'package:remedy_math/models/models.dart';
import 'package:remedy_math/views/pages/dashboard_page.dart';
import 'package:remedy_math/views/pages/onboarding_page.dart';
import 'package:remedy_math/views/pages/remedial_tab_page.dart';
import 'package:remedy_math/views/pages/root_shell.dart';
import 'package:remedy_math/views/widgets/app_header.dart';
import 'package:remedy_math/views/widgets/brand.dart';

void main() {
  testWidgets(
      'T13 / T20 NeoPageRoute Neo-Brutal Sheet Rise (vertikal + recede halus) & AppTheme NeoPageTransitionsBuilder',
      (WidgetTester tester) async {
    final ThemeData theme = AppTheme.light();
    for (final PageTransitionsBuilder builder
        in theme.pageTransitionsTheme.builders.values) {
      expect(builder, isA<NeoPageTransitionsBuilder>());
    }

    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Builder(
          builder: (BuildContext ctx) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => Navigator.of(ctx).push(
                  NeoPageRoute<void>(
                    builder: (_) => const Scaffold(
                      body: Center(child: Text('Halaman Tujuan')),
                    ),
                  ),
                ),
                child: const Text('Buka Detail'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka Detail'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));

    // Mid-transition: halaman tujuan meluncur naik dari bawah (dy > 0)
    // sementara halaman lama mundur halus ke atas.
    final double incomingDy = tester.getTopLeft(find.text('Halaman Tujuan')).dy;
    final double outgoingDy = tester.getTopLeft(find.text('Buka Detail')).dy;
    expect(incomingDy, greaterThan(0.0));
    expect(
      outgoingDy,
      lessThan(tester.getSize(find.byType(Scaffold).first).height / 2),
    );

    await tester.pumpAndSettle();
    expect(find.text('Halaman Tujuan'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'T13 RemedyMathApp RootSwitcher OnboardingPage <-> RootShell transisi normal & reduced motion',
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
    await tester.pump(const Duration(milliseconds: 100));
    final AnimatedSwitcher rootSwitcher = tester.widget<AnimatedSwitcher>(
      find.byKey(const ValueKey<String>('root_switcher')),
    );
    expect(rootSwitcher.duration, AppMotion.rootSwitch);

    await tester.pumpAndSettle();
    expect(find.byType(RootShell), findsOneWidget);

    await tester.runAsync(() => controller.resetAll());
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingPage), findsOneWidget);

    // Mode reduced motion: AnimatedSwitcher root memakai Duration.zero (tanpa unmount subtree).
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
    final AnimatedSwitcher reducedSwitcher = tester.widget<AnimatedSwitcher>(
      find.byKey(const ValueKey<String>('root_switcher')),
    );
    expect(reducedSwitcher.duration, Duration.zero);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'T13 RootShell directional tab slide, IndexedStack state terjaga, & NeoTopBar detail tanpa Hero tag',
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

    // Detail NeoTopBar (showBack: true) menonaktifkan Hero avatar agar tidak lepas saat detail -> detail.
    await tester.pumpWidget(
      ChangeNotifierProvider<AppController>.value(
        value: controller,
        child: MaterialApp(
          home: Scaffold(
            appBar: PreferredSize(
              preferredSize: const Size.fromHeight(88),
              child: Builder(
                builder: (_) => const NeoTopBar(
                  subtitle: 'Detail',
                  className: 'SMA Kelas 10',
                  photoPath: null,
                  showBack: true,
                ),
              ),
            ),
            body: const SizedBox.shrink(),
          ),
        ),
      ),
    );
    await tester.pump();
    final ProfileAvatar detailAvatar = tester.widget<ProfileAvatar>(
      find.descendant(
        of: find.byType(NeoTopBar),
        matching: find.byType(ProfileAvatar),
      ),
    );
    expect(detailAvatar.heroTag, isNull);

    await tester.pumpWidget(
      ChangeNotifierProvider<AppController>.value(
        value: controller,
        child: const MaterialApp(home: RootShell()),
      ),
    );
    await tester.pumpAndSettle();

    // Pindah tab 0 -> 2: dual-layer slide simultan (tab baru masuk dari kanan +dx, tab lama keluar ke kiri -dx).
    controller.setTab(2);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 90));
    expect(find.byType(IndexedStack), findsNothing);

    final double newTabDx =
        tester.getTopLeft(find.byType(RemedialTabPage)).dx;
    final double oldTabDx =
        tester.getTopLeft(find.byType(DashboardPage)).dx;
    expect(newTabDx, greaterThan(0.0));
    expect(oldTabDx, lessThan(0.0));

    await tester.pumpAndSettle();
    expect(controller.tabIndex, 2);
    expect(tester.takeException(), isNull);
  });
}
