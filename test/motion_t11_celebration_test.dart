import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:remedy_math/controllers/app_controller.dart';
import 'package:remedy_math/models/models.dart';
import 'package:remedy_math/views/flows.dart';
import 'package:remedy_math/views/widgets/answer_option.dart';
import 'package:remedy_math/views/widgets/neo_celebration.dart';

void main() {
  testWidgets(
      'T11 Flows.startPostTest menampilkan NeoCelebrationBurst saat lulus & tanpa burst saat gagal',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues(<String, Object>{});
    final AppController controller = AppController();
    await controller.init();
    addTearDown(controller.dispose);

    const String nodeId = 'n_operasi_bilangan';
    final List<Question> qs = controller.content.postTests[nodeId]!;

    await tester.pumpWidget(
      ChangeNotifierProvider<AppController>.value(
        value: controller,
        child: MaterialApp(
          home: Builder(
            builder: (BuildContext ctx) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => Flows.startPostTest(ctx, nodeId),
                  child: const Text('Buka Post-Test'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    Future<void> runPostTestAttempt({required bool answerCorrectly}) async {
      await tester.tap(find.text('Buka Post-Test'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      for (int i = 0; i < qs.length; i++) {
        final Question q = qs[i];
        final int pickIndex =
            answerCorrectly ? q.answerIndex : (q.answerIndex + 1) % q.options.length;
        await tester.tap(find.byType(AnswerOption).at(pickIndex));
        await tester.pump(const Duration(milliseconds: 220));
        if (i < qs.length - 1) {
          await tester.tap(find.text('Soal berikutnya'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 250));
        } else {
          await tester.tap(find.text('Selesai'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 250));
          await tester.tap(find.text('Kumpulkan'));
          await tester.pump();
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)),
          );
          await tester.pump();
          await tester.pumpAndSettle(
            const Duration(milliseconds: 100),
            EnginePhase.sendSemanticsUpdate,
            const Duration(seconds: 3),
          );
        }
      }
    }

    // Percobaan 1: semua salah -> Belum Tuntas tanpa NeoCelebrationBurst.
    await runPostTestAttempt(answerCorrectly: false);
    expect(find.text('Belum Tuntas'), findsOneWidget);
    expect(find.byType(NeoCelebrationBurst), findsNothing);
    await tester.tap(find.text('Kembali ke Beranda'));
    await tester.pumpAndSettle(
      const Duration(milliseconds: 100),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 3),
    );

    // Percobaan 2: semua benar -> Konsep Tuntas! dengan NeoCelebrationBurst.
    await runPostTestAttempt(answerCorrectly: true);
    expect(find.text('Konsep Tuntas!'), findsOneWidget);
    expect(find.byType(NeoCelebrationBurst), findsOneWidget);
    await tester.tap(find.text('Kembali ke Beranda'));
    await tester.pumpAndSettle(
      const Duration(milliseconds: 100),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 3),
    );
    expect(tester.takeException(), isNull);
  });
}
