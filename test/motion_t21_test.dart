import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:remedy_math/controllers/app_controller.dart';
import 'package:remedy_math/core/app_motion.dart';
import 'package:remedy_math/core/neo_page_route.dart';
import 'package:remedy_math/models/models.dart';
import 'package:remedy_math/views/pages/quiz_page.dart';
import 'package:remedy_math/views/pages/settings_page.dart';
import 'package:remedy_math/views/widgets/neo_motion.dart';

void main() {
  testWidgets(
      'T21 QuizPage via NeoPageRoute bebas ClipRRect full-screen & ScaleTransition keluar',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final AppController controller = AppController();
    await tester.runAsync(() => controller.init());
    addTearDown(controller.dispose);

    const Question sampleQ = Question(
      id: 'q1',
      nodeId: 'n1',
      category: 'Aljabar',
      moduleLabel: 'Bilangan Bulat',
      stem: 'Hasil dari operasi berikut adalah ...',
      expression: '-7 + 4',
      hint: 'Hitung selisih angka lalu ikuti tanda nilai mutlak terbesar.',
      options: <String>['-11', '-3', '3', '11'],
      answerIndex: 1,
      difficulty: 0.0,
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<AppController>.value(
        value: controller,
        child: MaterialApp(
          home: Builder(
            builder: (BuildContext ctx) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => Navigator.of(ctx).push(
                    NeoPageRoute<List<int?>>(
                      builder: (_) => const QuizPage(
                        title: 'Tes Diagnostik',
                        badge: 'DIAGNOSTIK',
                        questions: <Question>[sampleQ],
                        duration: Duration(minutes: 5),
                      ),
                    ),
                  ),
                  child: const Text('Mulai Soal'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Mulai Soal'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 90));

    // Tidak ada ClipRRect full-screen maupun ScaleTransition membungkus QuizPage.
    expect(
      find.ancestor(
        of: find.byType(QuizPage),
        matching: find.byType(ClipRRect),
      ),
      findsNothing,
    );
    expect(
      find.ancestor(
        of: find.byType(QuizPage),
        matching: find.byType(ScaleTransition),
      ),
      findsNothing,
    );
    expect(tester.getTopLeft(find.byType(QuizPage)).dy, greaterThan(0.0));

    await tester.pumpAndSettle();
    expect(find.byType(QuizPage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'T21 NeoReveal & SettingsPage memakai FadeTransition composited tanpa Opacity saveLayer',
      (WidgetTester tester) async {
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
        child: const MaterialApp(
          home: Scaffold(
            body: NeoReveal(
              index: 1,
              child: Text('Kartu Profil Ringan'),
            ),
          ),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 80));
    expect(find.byType(FadeTransition), findsOneWidget);
    expect(find.byType(SlideTransition), findsOneWidget);
    expect(find.byType(Opacity), findsNothing);

    await tester.pumpAndSettle();

    // Push ke SettingsPage dan pastikan bebas Opacity saveLayer widget.
    await tester.pumpWidget(
      ChangeNotifierProvider<AppController>.value(
        value: controller,
        child: MaterialApp(
          home: Builder(
            builder: (BuildContext ctx) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => Navigator.of(ctx).push(
                    NeoPageRoute<void>(
                      builder: (_) => const SettingsPage(),
                    ),
                  ),
                  child: const Text('Buka Pengaturan'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka Pengaturan'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      find.ancestor(
        of: find.byType(SettingsPage),
        matching: find.byType(ClipRRect),
      ),
      findsNothing,
    );
    expect(
      find.ancestor(
        of: find.byType(SettingsPage),
        matching: find.byType(Opacity),
      ),
      findsNothing,
    );

    await tester.pumpAndSettle();
    expect(find.byType(SettingsPage), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Reduced motion memotong durasi NeoPageRoute ke 0.
    expect(AppMotion.routeForward, const Duration(milliseconds: 380));
  });
}
