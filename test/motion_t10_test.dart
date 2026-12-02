import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:remedy_math/controllers/app_controller.dart';
import 'package:remedy_math/models/models.dart';
import 'package:remedy_math/views/pages/quiz_page.dart';
import 'package:remedy_math/views/widgets/hint_box.dart';

const List<Question> _sampleQuestions = <Question>[
  Question(
    id: 't10_q1',
    nodeId: 'n1',
    category: 'Aljabar',
    moduleLabel: 'Aljabar Dasar',
    stem: 'Hasil dari 2(x + 3) adalah?',
    expression: '2(x + 3)',
    hint: 'Kalikan 2 ke masing-masing suku di dalam kurung.',
    options: <String>['2x + 3', '2x + 6', 'x + 6', '2x + 5'],
    answerIndex: 1,
    difficulty: 0.0,
  ),
  Question(
    id: 't10_q2',
    nodeId: 'n1',
    category: 'Aljabar',
    moduleLabel: 'Aljabar Dasar',
    stem: 'Nilai 5 - (-2) adalah?',
    expression: '5 - (-2)',
    hint: 'Pengurangan bilangan negatif sama dengan penjumlahan.',
    options: <String>['3', '-3', '7', '-7'],
    answerIndex: 2,
    difficulty: 0.0,
  ),
  Question(
    id: 't10_q3',
    nodeId: 'n1',
    category: 'Aljabar',
    moduleLabel: 'Aljabar Dasar',
    stem: 'Sederhanakan 3a + 4a!',
    expression: '3a + 4a',
    hint: 'Jumlahkan koefisien suku sejenis.',
    options: <String>['7a', '12a', '7a²', 'a'],
    answerIndex: 0,
    difficulty: 0.0,
  ),
];

Widget _wrapQuiz({bool disableAnimations = false}) => MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: ChangeNotifierProvider<AppController>.value(
        value: AppController(),
        child: const MaterialApp(
          home: QuizPage(
            title: 'Kuis Uji T10',
            badge: '3 soal',
            questions: _sampleQuestions,
            duration: Duration(minutes: 5),
            showHints: true,
          ),
        ),
      ),
    );

void main() {
  testWidgets(
      'T10 QuizPage instant heading, 180ms HintBox open/close, & interruptible Next/Prev di 390x844',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrapQuiz());

    // Heading kuis & soal pertama langsung muncul di frame 0 tanpa NeoReveal.
    expect(find.text('3 SOAL'), findsOneWidget);
    expect(find.text('05:00'), findsOneWidget);
    expect(find.text('Hasil dari 2(x + 3) adalah?'), findsOneWidget);

    // Pilih opsi & buka Petunjuk lalu tutup Petunjuk (paralel <= 180ms).
    await tester.tap(find.text('2x + 6'));
    await tester.pump(const Duration(milliseconds: 150));

    await tester.ensureVisible(find.text('Petunjuk'));
    await tester.pump();
    await tester.tap(find.text('Petunjuk'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(HintBox), findsOneWidget);
    expect(find.text('Tutup petunjuk'), findsOneWidget);

    await tester.tap(find.text('Tutup petunjuk'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Petunjuk'), findsOneWidget);

    // Rapid interruptible Next -> Next -> Prev (< 180ms antar ketukan).
    await tester.ensureVisible(find.text('Soal berikutnya'));
    await tester.pump();
    await tester.tap(find.text('Soal berikutnya')); // Q1 -> Q2
    await tester.pump(const Duration(milliseconds: 70));

    await tester.ensureVisible(find.text('Soal berikutnya'));
    await tester.pump();
    await tester.tap(find.text('Soal berikutnya')); // Q2 -> Q3 (mid-flight)
    await tester.pump(const Duration(milliseconds: 70));

    await tester.ensureVisible(find.text('Soal sebelumnya'));
    await tester.pump();
    await tester.tap(find.text('Soal sebelumnya')); // Q3 -> Q2 (reverse mid-flight)
    await tester.pump(const Duration(milliseconds: 220));

    expect(find.text('Nilai 5 - (-2) adalah?'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('T10 Reduced motion menonaktifkan animasi soal, hint, & tombol kembali',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrapQuiz(disableAnimations: true));
    await tester.tap(find.text('Petunjuk'));
    await tester.pump();
    expect(find.byType(HintBox), findsOneWidget);

    await tester.tap(find.text('Tutup petunjuk'));
    await tester.pump();
    expect(find.byType(HintBox), findsNothing);

    await tester.ensureVisible(find.text('Soal berikutnya'));
    await tester.pump();
    await tester.tap(find.text('Soal berikutnya'));
    await tester.pump();
    expect(find.text('Nilai 5 - (-2) adalah?'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
