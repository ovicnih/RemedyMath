import 'package:flutter_test/flutter_test.dart';

import 'package:remedy_math/controllers/quiz_controller.dart';
import 'package:remedy_math/models/models.dart';

Question _q(String id) => Question(
      id: id,
      nodeId: 'n1',
      category: 'Aljabar',
      moduleLabel: 'Modul 1',
      stem: 'Hitung $id',
      expression: 'x + 1 = 2',
      hint: 'Pindah ruas',
      options: const <String>['1', '2', '3', '4'],
      answerIndex: 0,
      difficulty: 0.0,
    );

void main() {
  test('state kosong ditangani aman tanpa crash dan tanpa timer aktif', () {
    final QuizController c = QuizController(
      questions: const <Question>[],
      duration: const Duration(minutes: 5),
    );
    expect(c.isEmpty, isTrue);
    expect(c.currentQuestion, isNull);
    expect(c.progressRatio, 0.0);
    expect(c.tryFinish(), isNull);
    c.dispose();
  });

  test('pilih jawaban, tandai ragu-ragu, coretan, dan navigasi indeks', () {
    final QuizController c = QuizController(
      questions: <Question>[_q('q1'), _q('q2'), _q('q3')],
      duration: const Duration(minutes: 5),
    );
    addTearDown(c.dispose);

    expect(c.index, 0);
    expect(c.unansweredCount, 3);
    expect(c.tryFinish(), isNull);

    c.selectAnswer(1);
    c.toggleFlag();
    c.setNote(0, '2x = 4');
    expect(c.currentAnswer, 1);
    expect(c.currentFlag, isTrue);
    expect(c.currentNote, '2x = 4');
    expect(c.unansweredCount, 2);

    c.next();
    expect(c.index, 1);
    c.next();
    expect(c.index, 2);
    expect(c.isLast, isTrue);

    c.jumpToFirstUnanswered();
    expect(c.index, 1);

    c.selectAnswer(0);
    c.goTo(2);
    c.selectAnswer(2);
    expect(c.unansweredCount, 0);

    final List<int?>? result = c.tryFinish();
    expect(result, <int?>[1, 0, 2]);
    expect(c.finished, isTrue);
    expect(c.tryFinish(), isNull);
  });

  testWidgets(
      'timer habis saat ada soal kosong memicu timeout callback bukan autoSubmit',
      (WidgetTester tester) async {
    bool timedOut = false;
    List<int?>? autoSubmitted;
    final QuizController c = QuizController(
      questions: <Question>[_q('q1'), _q('q2')],
      duration: const Duration(seconds: 2),
      onTimeoutWithUnanswered: () => timedOut = true,
      onAutoSubmit: (List<int?> ans) => autoSubmitted = ans,
    );

    await tester.pump(const Duration(seconds: 2));
    expect(timedOut, isTrue);
    expect(autoSubmitted, isNull);
    c.dispose();
  });

  testWidgets('timer habis saat semua soal terisi memicu autoSubmit',
      (WidgetTester tester) async {
    bool timedOut = false;
    List<int?>? autoSubmitted;
    final QuizController c = QuizController(
      questions: <Question>[_q('q1')],
      duration: const Duration(seconds: 2),
      onTimeoutWithUnanswered: () => timedOut = true,
      onAutoSubmit: (List<int?> ans) => autoSubmitted = ans,
    );
    c.selectAnswer(3);

    await tester.pump(const Duration(seconds: 2));
    expect(timedOut, isFalse);
    expect(autoSubmitted, <int?>[3]);
    c.dispose();
  });
}
