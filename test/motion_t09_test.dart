import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:remedy_math/core/app_colors.dart';
import 'package:remedy_math/views/widgets/app_bottom_nav.dart';
import 'package:remedy_math/views/widgets/neo_button.dart';
import 'package:remedy_math/views/widgets/neo_card.dart';

void main() {
  testWidgets(
      'T09 NeoButton & NeoCard spring press/release interruptible & safe dispose mid-spring',
      (WidgetTester tester) async {
    int clicks = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: <Widget>[
              NeoButton(label: 'Mulai', onPressed: () => clicks++),
              NeoCard(
                onTap: () => clicks++,
                child: const Text('Kartu Interaktif'),
              ),
            ],
          ),
        ),
      ),
    );

    // 1) Normal press -> release -> settle.
    final TestGesture gBtn =
        await tester.startGesture(tester.getCenter(find.text('Mulai')));
    await tester.pump(const Duration(milliseconds: 45));
    await gBtn.up();
    await tester.pump(const Duration(milliseconds: 30));

    // 2) Interrupt mid-spring release with an immediate second press.
    final TestGesture gInterrupt =
        await tester.startGesture(tester.getCenter(find.text('Mulai')));
    await tester.pump(const Duration(milliseconds: 25));
    await gInterrupt.up();
    await tester.pumpAndSettle();

    // 3) Card press -> release -> unmount while SpringSimulation is still active.
    final TestGesture gCard = await tester.startGesture(
      tester.getCenter(find.text('Kartu Interaktif')),
    );
    await tester.pump(const Duration(milliseconds: 45));
    await gCard.up();
    await tester.pump(const Duration(milliseconds: 20));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();

    expect(clicks, 3);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'T09 Reduced motion (disableAnimations) mematikan spring & color anim pada NeoButton, NeoCard, AppBottomNav',
      (WidgetTester tester) async {
    int clicks = 0;
    Color cardColor = AppColors.surface;
    int tab = 0;

    const List<AppBottomNavItem> items = <AppBottomNavItem>[
      AppBottomNavItem(
        label: 'Beranda',
        icon: Icons.home_outlined,
        selectedIcon: Icons.home_rounded,
      ),
      AppBottomNavItem(
        label: 'Progres',
        icon: Icons.insert_chart_outlined,
        selectedIcon: Icons.insert_chart_rounded,
      ),
    ];

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: StatefulBuilder(
          builder: (BuildContext ctx, StateSetter setState) => MaterialApp(
            home: Scaffold(
              body: Column(
                children: <Widget>[
                  NeoButton(label: 'Instan', onPressed: () => clicks++),
                  NeoCard(
                    color: cardColor,
                    onTap: () => setState(() {
                      clicks++;
                      cardColor = AppColors.accentYellow;
                    }),
                    child: const Text('Kartu Instan'),
                  ),
                ],
              ),
              bottomNavigationBar: AppBottomNav(
                currentIndex: tab,
                destinations: items,
                onSelect: (int i) => setState(() => tab = i),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Instan'));
    await tester.tap(find.text('Kartu Instan'));
    await tester.tap(find.text('Progres'));
    await tester.pump();

    expect(clicks, 2);
    expect(tab, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('T09 AppBottomNav sliding dock sejajar geometris & >= 48dp di 360x640',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    int active = 0;
    const List<AppBottomNavItem> items = <AppBottomNavItem>[
      AppBottomNavItem(
        label: 'Beranda',
        icon: Icons.home_outlined,
        selectedIcon: Icons.home_rounded,
      ),
      AppBottomNavItem(
        label: 'Diagnostik',
        icon: Icons.assignment_outlined,
        selectedIcon: Icons.assignment_rounded,
      ),
      AppBottomNavItem(
        label: 'Remedial',
        icon: Icons.menu_book_outlined,
        selectedIcon: Icons.menu_book_rounded,
      ),
      AppBottomNavItem(
        label: 'Progres',
        icon: Icons.insert_chart_outlined,
        selectedIcon: Icons.insert_chart_rounded,
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) => Scaffold(
            body: const SizedBox.expand(),
            bottomNavigationBar: AppBottomNav(
              currentIndex: active,
              destinations: items,
              onSelect: (int i) => setState(() => active = i),
            ),
          ),
        ),
      ),
    );

    // Target sentuh setiap tab >= 48dp.
    expect(tester.getSize(find.byType(InkWell).first).height, greaterThanOrEqualTo(48));

    await tester.tap(find.text('Remedial'));
    await tester.pumpAndSettle();

    expect(active, 2);
    final double pillCenterX =
        tester.getCenter(find.byKey(const ValueKey<String>('nav_active_pill'))).dx;
    final double labelCenterX = tester.getCenter(find.text('Remedial')).dx;
    expect((pillCenterX - labelCenterX).abs(), lessThan(2.0));
    expect(tester.takeException(), isNull);
  });
}
