import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:remedy_math/controllers/app_controller.dart';
import 'package:remedy_math/core/app_constants.dart';
import 'package:remedy_math/models/models.dart';
import 'package:remedy_math/services/local_storage_service.dart';
import 'package:remedy_math/views/pages/quiz_page.dart';
import 'package:remedy_math/views/pages/remedial_page.dart';
import 'package:remedy_math/views/widgets/video_lesson.dart';

void main() {
  test('UserProfile.firstName aman untuk spasi dan copyWith menjaga field', () {
    const UserProfile blank = UserProfile(
      name: '   ',
      className: 'SMA Kelas 10',
      school: '',
    );
    expect(blank.firstName, 'Siswa');

    const UserProfile base = UserProfile(
      name: '  Nadia Putri ',
      className: 'SMA Kelas 10',
      school: 'SMAN 1 Bandung',
    );
    expect(base.firstName, 'Nadia');

    final UserProfile updated = base.copyWith(photoPath: 'foto_crop.jpg');
    expect(updated.name, '  Nadia Putri ');
    expect(updated.photoPath, 'foto_crop.jpg');
    expect(updated.copyWith(clearPhoto: true).photoPath, isNull);
  });

  test('LocalStorageService tidak crash saat JSON lokal korup', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      AppConstants.keyProfile: '{rusak',
      AppConstants.keySessions:
          '[{"nodeId":"ok","score":80,"passed":true,"date":"2026-12-01T10:00:00.000Z"}, {"bad":1}]',
      'remedimath.theta_history':
          '[{"theta":0.5,"date":"2026-12-01T10:00:00.000Z","label":"Diag"}, "corrupt"]',
    });
    final LocalStorageService storage = LocalStorageService();
    await storage.init();

    expect(storage.loadProfile(), isNull);
    final List<RemedialSession> sessions = storage.loadSessions();
    expect(sessions.length, 1);
    expect(sessions.first.nodeId, 'ok');

    final List<ThetaPoint> history = storage.loadHistory();
    expect(history.length, 1);
    expect(history.first.theta, 0.5);
  });

  testWidgets(
      'QuizPage auto-submit saat dialog keluar terbuka tidak melempar TypeError',
      (WidgetTester tester) async {
    const List<Question> qs = <Question>[
      Question(
        id: 'q1',
        nodeId: 'n1',
        category: 'Aljabar',
        moduleLabel: 'Aljabar',
        stem: '1 + 1 = ?',
        expression: '1 + 1',
        hint: 'Hitung penjumlahan sederhana',
        options: <String>['1', '2', '3', '4'],
        answerIndex: 1,
        difficulty: 0.0,
      ),
    ];

    List<int?>? received;
    await tester.pumpWidget(
      ChangeNotifierProvider<AppController>.value(
        value: AppController(),
        child: MaterialApp(
          home: Builder(
            builder: (BuildContext context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  received = await Navigator.of(context).push<List<int?>>(
                    MaterialPageRoute<List<int?>>(
                      builder: (_) => const QuizPage(
                        title: 'Uji Timer',
                        badge: '1 soal',
                        questions: qs,
                        duration: Duration(seconds: 2),
                      ),
                    ),
                  );
                },
                child: const Text('Buka Kuis'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka Kuis'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    // Jawab seluruh soal lalu buka dialog konfirmasi keluar sebelum timer habis.
    await tester.tap(find.text('2'));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.arrow_back_rounded).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Keluar dari tes?'), findsOneWidget);

    // Biarkan timer 2 detik habis selagi dialog berada di atas QuizPage.
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 400));

    expect(tester.takeException(), isNull);
    expect(received, <int?>[1]);
  });

  testWidgets('RemedialPage menampilkan teks info wajib tonton saat belum selesai',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues(<String, Object>{});
    final AppController controller = AppController();
    await controller.init();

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
    expect(find.byType(VideoLessonPlayer), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
