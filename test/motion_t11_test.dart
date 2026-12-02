import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:remedy_math/controllers/app_controller.dart';
import 'package:remedy_math/core/app_colors.dart';
import 'package:remedy_math/views/pages/remedial_page.dart';
import 'package:remedy_math/views/widgets/neo_button.dart';
import 'package:remedy_math/views/widgets/neo_celebration.dart';

void main() {
  testWidgets(
      'T11 NeoCelebrationBurst one-shot settle, aman di-dispose di tengah, & pose statis reduced motion',
      (WidgetTester tester) async {
    // Verifikasi one-shot burst selesai penuh via pumpAndSettle tanpa ticker menggantung.
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: NeoCelebrationBurst(
              child: Icon(Icons.verified, size: 48, color: AppColors.ink),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.verified), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Unmount tepat di tengah animasi harus bebas leak/error.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: NeoCelebrationBurst(
              key: ValueKey<String>('mid_dispose'),
              child: Icon(Icons.verified, size: 48),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 220));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    expect(tester.takeException(), isNull);

    // Reduced motion: pose statis langsung tampil tanpa loop/error.
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          home: Scaffold(
            body: Center(
              child: NeoCelebrationBurst(
                child: Icon(Icons.verified, size: 48),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.verified), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'T11 RemedialPage unlock studied false -> true memicu transisi, mengaktifkan tombol, & hormati reduced motion',
      (WidgetTester tester) async {
    // Lebar ponsel 390 dengan tinggi cukup agar seluruh ListView ter-build serempak.
    tester.view.physicalSize = const Size(390, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues(<String, Object>{});
    final AppController controller = AppController();
    await controller.init();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider<AppController>.value(
        value: controller,
        child: const MaterialApp(
          home: RemedialPage(nodeId: 'n_operasi_bilangan'),
        ),
      ),
    );
    await tester.pump();

    expect(
      find.text('Tonton video sampai selesai untuk membuka post-test.'),
      findsOneWidget,
    );
    final NeoButton lockedBtn = tester.widget<NeoButton>(
      find.widgetWithText(NeoButton, 'Mulai post-test'),
    );
    expect(lockedBtn.onPressed, isNull);

    // Tandai video selesai -> memicu one-shot unlock pop & aktifkan tombol post-test.
    await tester.runAsync(() => controller.markStudied('n_operasi_bilangan'));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(
      find.text('✓ Video selesai ditonton. Post-test sudah bisa dibuka.'),
      findsOneWidget,
    );
    final NeoButton unlockedBtn = tester.widget<NeoButton>(
      find.widgetWithText(NeoButton, 'Mulai post-test'),
    );
    expect(unlockedBtn.onPressed, isNotNull);
    expect(tester.takeException(), isNull);

    // Mode reduced motion: tidak ada assertion/error saat rebuild unlocked.
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: ChangeNotifierProvider<AppController>.value(
          value: controller,
          child: const MaterialApp(
            home: RemedialPage(nodeId: 'n_operasi_bilangan'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Mulai post-test'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
