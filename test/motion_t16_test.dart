import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:remedy_math/controllers/app_controller.dart';
import 'package:remedy_math/models/models.dart';
import 'package:remedy_math/views/pages/dashboard_page.dart';
import 'package:remedy_math/views/pages/diagnostic_page.dart';
import 'package:remedy_math/views/pages/progress_page.dart';
import 'package:remedy_math/views/pages/remedial_tab_page.dart';
import 'package:remedy_math/views/pages/root_shell.dart';
import 'package:remedy_math/views/widgets/app_bottom_nav.dart';
import 'package:remedy_math/views/widgets/brand.dart';

void main() {
  testWidgets(
      'T16 Dual-layer RootShell tab 0->3 & 3->0 simultan, tanpa kedipan perantara, & state scroll terjaga',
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

    // Scroll Beranda ke bawah sebelum pindah tab.
    await tester.drag(find.byType(ListView).first, const Offset(0, -140));
    await tester.pumpAndSettle();
    final ScrollableState homeScrollBefore = tester.state<ScrollableState>(
      find.descendant(
        of: find.byType(DashboardPage),
        matching: find.byType(Scrollable),
      ).first,
    );
    final double savedScrollPixels = homeScrollBefore.position.pixels;
    expect(savedScrollPixels, greaterThan(40.0));

    // Lompat 0 -> 3 langsung: hanya Beranda & Progres yang tampil, tanpa tab Diagnostik/Remedial.
    controller.setTab(3);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 90));

    expect(find.byType(ProgressPage), findsOneWidget);
    expect(find.byType(DashboardPage), findsOneWidget);
    expect(find.byType(DiagnosticPage), findsNothing);
    expect(find.byType(RemedialTabPage), findsNothing);

    final double progressDx = tester.getTopLeft(find.byType(ProgressPage)).dx;
    final double homeDx = tester.getTopLeft(find.byType(DashboardPage)).dx;
    expect(progressDx, greaterThan(0.0));
    expect(homeDx, lessThan(0.0));

    // Pastikan hanya 1 HeroMode level tab di RootShell yang aktif saat transisi.
    final List<HeroMode> activeTabHeroes = tester
        .widgetList<HeroMode>(
          find.byWidgetPredicate(
            (Widget w) => w is HeroMode && w.child is IgnorePointer,
            skipOffstage: false,
          ),
        )
        .where((HeroMode h) => h.enabled)
        .toList();
    expect(activeTabHeroes.length, 1);

    // Balik 3 -> 0 dan pastikan scroll Beranda terjaga.
    await tester.pumpAndSettle();
    controller.setTab(0);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 90));
    expect(tester.getTopLeft(find.byType(DashboardPage)).dx, lessThan(0.0));
    expect(tester.getTopLeft(find.byType(ProgressPage)).dx, greaterThan(0.0));

    await tester.pumpAndSettle();
    final ScrollableState homeScrollAfter = tester.state<ScrollableState>(
      find.descendant(
        of: find.byType(DashboardPage),
        matching: find.byType(Scrollable),
      ).first,
    );
    expect(homeScrollAfter.position.pixels, closeTo(savedScrollPixels, 1.0));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'T16 AppBottomNav SpringSimulation pill stretch, rapid-tap interruption, & reduced motion',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues(<String, Object>{});
    final AppController controller = AppController();
    await tester.runAsync(() async {
      await controller.init();
      await controller.saveProfile(const UserProfile(
        name: 'Bima Pratama',
        className: 'SMA Kelas 11',
        school: 'SMAN 2',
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

    // Tap cepat Beranda -> Remedial -> Diagnostik (interrupt mid-spring).
    await tester.tap(find.text('Remedial'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));

    final Iterable<Transform> transforms = tester.widgetList<Transform>(
      find.descendant(
        of: find.byType(AppBottomNav),
        matching: find.byType(Transform),
      ),
    );
    expect(transforms, isNotEmpty);

    await tester.tap(find.text('Diagnostik'));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(controller.tabIndex, 1);

    final double pillDx = tester
        .getCenter(find.byKey(const ValueKey<String>('nav_active_pill')))
        .dx;
    final double diagDx = tester.getCenter(find.text('Diagnostik')).dx;
    expect((pillDx - diagDx).abs(), lessThan(2.0));

    // Reduced motion: langsung mendarat instan tanpa animasi outgoing layer.
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: ChangeNotifierProvider<AppController>.value(
          value: controller,
          child: const MaterialApp(home: RootShell()),
        ),
      ),
    );
    await tester.pump();

    controller.setTab(3);
    await tester.pump();
    expect(controller.tabIndex, 3);
    expect(find.byType(ProgressPage), findsOneWidget);
    expect(find.byType(DiagnosticPage), findsNothing);
    expect(
      find
          .byWidgetPredicate(
            (Widget w) =>
                w is ProfileAvatar && w.heroTag == ProfileAvatar.heroTagProfile,
          )
          .evaluate()
          .length,
      1,
    );
    expect(tester.takeException(), isNull);
  });
}
