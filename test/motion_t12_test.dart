import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:remedy_math/controllers/app_controller.dart';
import 'package:remedy_math/core/app_motion.dart';
import 'package:remedy_math/core/neo_page_route.dart';
import 'package:remedy_math/models/models.dart';
import 'package:remedy_math/views/pages/root_shell.dart';
import 'package:remedy_math/views/pages/settings_page.dart';
import 'package:remedy_math/views/widgets/bento_visuals.dart';
import 'package:remedy_math/views/widgets/brand.dart';
import 'package:remedy_math/views/widgets/neo_progress_bar.dart';
import 'package:remedy_math/views/widgets/theta_trend_chart.dart';

void main() {
  testWidgets(
      'T12 NeoPageRoute slideHorizontal, slideUp return value, & Duration.zero pada reduced motion',
      (WidgetTester tester) async {
    NeoPageRoute<Uint8List>? capturedModalRoute;
    NeoPageRoute<void>? capturedDetailRoute;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (BuildContext ctx) => Scaffold(
            body: Column(
              children: <Widget>[
                ElevatedButton(
                  onPressed: () {
                    capturedDetailRoute = NeoPageRoute<void>(
                      builder: (_) => const Scaffold(body: Text('Detail Page')),
                    );
                    Navigator.of(ctx).push(capturedDetailRoute!);
                  },
                  child: const Text('Push Detail'),
                ),
                ElevatedButton(
                  onPressed: () {
                    capturedModalRoute = NeoPageRoute<Uint8List>(
                      style: NeoRouteStyle.slideUp,
                      fullscreenDialog: true,
                      builder: (BuildContext inner) => Scaffold(
                        body: ElevatedButton(
                          onPressed: () => Navigator.of(inner).pop(
                            Uint8List.fromList(<int>[1, 2, 3]),
                          ),
                          child: const Text('Done Modal'),
                        ),
                      ),
                    );
                    Navigator.of(ctx).push(capturedModalRoute!);
                  },
                  child: const Text('Push Modal'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Push Detail'));
    await tester.pumpAndSettle();
    expect(find.text('Detail Page'), findsOneWidget);
    expect(
      capturedDetailRoute!.transitionDuration,
      AppMotion.routeForward,
    );
    expect(
      capturedDetailRoute!.reverseTransitionDuration,
      AppMotion.routeReverse,
    );
    Navigator.of(tester.element(find.text('Detail Page'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Push Modal'));
    await tester.pumpAndSettle();
    expect(find.text('Done Modal'), findsOneWidget);
    expect(capturedModalRoute!.style, NeoRouteStyle.slideUp);
    expect(capturedModalRoute!.fullscreenDialog, isTrue);

    await tester.tap(find.text('Done Modal'));
    await tester.pumpAndSettle();
    expect(await capturedModalRoute!.popped, <int>[1, 2, 3]);

    // Mode reduced motion: transitionDuration & reverseTransitionDuration menjadi 0.
    NeoPageRoute<void>? reducedRoute;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          home: Builder(
            builder: (BuildContext ctx) => Scaffold(
              body: ElevatedButton(
                onPressed: () {
                  reducedRoute = NeoPageRoute<void>(
                    builder: (_) => const Scaffold(body: Text('Reduced Detail')),
                  );
                  Navigator.of(ctx).push(reducedRoute!);
                },
                child: const Text('Push Reduced'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Push Reduced'));
    await tester.pump();
    expect(reducedRoute!.transitionDuration, Duration.zero);
    expect(reducedRoute!.reverseTransitionDuration, Duration.zero);
    expect(find.text('Reduced Detail'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'T12 Hero ProfileAvatar pada RootShell multi-tab IndexedStack bebas duplikat tag ke SettingsPage',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues(<String, Object>{});
    final AppController controller = AppController();
    await controller.init();
    await controller.saveProfile(const UserProfile(
      name: 'Nadia Putri',
      className: 'SMA Kelas 10',
      school: 'SMAN 1 Bandung',
    ));
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider<AppController>.value(
        value: controller,
        child: const MaterialApp(home: RootShell()),
      ),
    );
    await tester.pumpAndSettle();

    // Pindah-pindah antar 4 tab lalu buka SettingsPage dari avatar aktif.
    for (final int tab in <int>[1, 2, 3, 2, 0]) {
      controller.setTab(tab);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 180));
    }
    await tester.pumpAndSettle();

    final Finder allAvatarButtons = find.byWidgetPredicate(
      (Widget w) =>
          w is ProfileAvatar && w.heroTag == ProfileAvatar.heroTagProfile,
      skipOffstage: false,
    );
    expect(allAvatarButtons, findsNWidgets(4));

    // Hanya tab aktif yang visible & mengaktifkan HeroMode.
    await tester.tap(find.byWidgetPredicate(
      (Widget w) =>
          w is ProfileAvatar && w.heroTag == ProfileAvatar.heroTagProfile,
    ));
    await tester.pumpAndSettle();

    expect(find.byType(SettingsPage), findsOneWidget);
    expect(tester.takeException(), isNull);

    Navigator.of(tester.element(find.byType(SettingsPage))).pop();
    await tester.pumpAndSettle();
    expect(find.byType(RootShell), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Buka dari tab selain 0 (tab 2 Remedial) -> tetap aman Hero -> pop.
    controller.setTab(2);
    await tester.pumpAndSettle();
    await tester.tap(find.byWidgetPredicate(
      (Widget w) =>
          w is ProfileAvatar && w.heroTag == ProfileAvatar.heroTagProfile,
    ));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsPage), findsOneWidget);
    expect(tester.takeException(), isNull);
    Navigator.of(tester.element(find.byType(SettingsPage))).pop();
    await tester.pumpAndSettle();
  });

  testWidgets(
      'T12 NeoArcGauge & NeoProgressBar update nilai 0.3 -> 0.8 mulus tanpa reset ke 0 & patuh reduced motion',
      (WidgetTester tester) async {
    double current = 0.3;

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (_, void Function(void Function()) setState) => Scaffold(
            body: Column(
              children: <Widget>[
                NeoArcGauge(fraction: current, centerValue: '30%'),
                NeoProgressBar(value: current),
                ElevatedButton(
                  onPressed: () => setState(() => current = 0.8),
                  child: const Text('Update Nilai'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Perbarui nilai 0.3 -> 0.8, cek pertengahan animasi tidak pernah reset ke 0.
    await tester.tap(find.text('Update Nilai'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));

    final Iterable<CustomPaint> paints = tester.widgetList<CustomPaint>(
      find.descendant(
        of: find.byType(NeoArcGauge),
        matching: find.byType(CustomPaint),
      ),
    );
    final dynamic arcPainter = paints.first.painter;
    expect((arcPainter.fraction as double) >= 0.3, isTrue);

    await tester.pumpAndSettle();
    final dynamic settledPainter = tester
        .widgetList<CustomPaint>(
          find.descendant(
            of: find.byType(NeoArcGauge),
            matching: find.byType(CustomPaint),
          ),
        )
        .first
        .painter;
    expect(settledPainter.fraction, closeTo(0.8, 0.001));

    // Reduced motion: langsung target tanpa TweenAnimationBuilder.
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: <Widget>[
                  const NeoArcGauge(fraction: 0.8, centerValue: '80%'),
                  const NeoProgressBar(value: 0.8),
                  const NeoMiniBarChart(values: <double>[0.4, 0.7, 0.9]),
                  ThetaTrendChart(
                    points: <ThetaPoint>[
                      ThetaPoint(
                        theta: -0.4,
                        date: DateTime(2026, 12, 1),
                        label: 'Diagnostik',
                      ),
                      ThetaPoint(
                        theta: 0.35,
                        date: DateTime(2026, 12, 2),
                        label: 'Post-test',
                      ),
                    ],
                    normalizeTheta: (double t) => ((t + 2.0) / 4.0).clamp(0.0, 1.0),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(
      find.descendant(
        of: find.byType(NeoArcGauge),
        matching: find.byType(TweenAnimationBuilder<double>),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byType(NeoProgressBar),
        matching: find.byType(TweenAnimationBuilder<double>),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byType(NeoMiniBarChart),
        matching: find.byType(TweenAnimationBuilder<double>),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byType(ThetaTrendChart),
        matching: find.byType(TweenAnimationBuilder<double>),
      ),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });
}
