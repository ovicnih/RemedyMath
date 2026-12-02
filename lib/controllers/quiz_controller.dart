import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../models/models.dart';

/// State manager & timer kuis (diagnostik maupun post-test).
///
/// Memisahkan seluruh logika jawaban, penandaan ragu-ragu, coretan per butir,
/// navigasi nomor soal, serta countdown timer dari widget UI (`AGENTS.md §3`).
class QuizController extends ChangeNotifier {
  QuizController({
    required this.questions,
    required Duration duration,
    this.onTimeoutWithUnanswered,
    this.onAutoSubmit,
  })  : _answers = List<int?>.filled(questions.length, null),
        _flags = List<bool>.filled(questions.length, false),
        _notes = List<String>.filled(questions.length, ''),
        timeLeft = ValueNotifier<Duration>(
          duration < Duration.zero ? Duration.zero : duration,
        ) {
    if (questions.isNotEmpty) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) => _onTick());
    }
  }

  final List<Question> questions;
  final VoidCallback? onTimeoutWithUnanswered;
  final void Function(List<int?> answers)? onAutoSubmit;

  final List<int?> _answers;
  final List<bool> _flags;
  final List<String> _notes;
  final ValueNotifier<Duration> timeLeft;

  Timer? _timer;
  int _index = 0;
  bool _finished = false;
  bool _disposed = false;

  bool get isEmpty => questions.isEmpty;
  int get total => questions.length;
  int get index => _index;
  bool get isLast => total > 0 && _index == total - 1;
  bool get finished => _finished;

  Question? get currentQuestion =>
      (_index >= 0 && _index < total) ? questions[_index] : null;

  List<int?> get answers => UnmodifiableListView<int?>(_answers);
  List<bool> get flags => UnmodifiableListView<bool>(_flags);
  List<String> get notes => UnmodifiableListView<String>(_notes);

  int? get currentAnswer =>
      (_index >= 0 && _index < _answers.length) ? _answers[_index] : null;

  bool get currentFlag =>
      (_index >= 0 && _index < _flags.length) && _flags[_index];

  String get currentNote =>
      (_index >= 0 && _index < _notes.length) ? _notes[_index] : '';

  int get unansweredCount => _answers.where((int? a) => a == null).length;
  int get answeredCount => total - unansweredCount;
  int get flaggedCount => _flags.where((bool f) => f).length;
  double get progressRatio => total == 0 ? 0.0 : (_index + 1) / total;

  void selectAnswer(int optionIndex) {
    if (_finished || isEmpty) return;
    if (_answers[_index] == optionIndex) return;
    _answers[_index] = optionIndex;
    notifyListeners();
  }

  void toggleFlag() {
    if (_finished || isEmpty) return;
    _flags[_index] = !_flags[_index];
    notifyListeners();
  }

  void setNote(int questionIndex, String text) {
    if (_finished || questionIndex < 0 || questionIndex >= _notes.length) {
      return;
    }
    _notes[questionIndex] = text;
    notifyListeners();
  }

  void goTo(int targetIndex) {
    if (_finished || targetIndex < 0 || targetIndex >= total) return;
    if (_index == targetIndex) return;
    _index = targetIndex;
    notifyListeners();
  }

  void next() => goTo(_index + 1);
  void prev() => goTo(_index - 1);

  int firstUnansweredIndex() {
    for (int i = 0; i < _answers.length; i++) {
      if (_answers[i] == null) return i;
    }
    return total > 0 ? total - 1 : 0;
  }

  void jumpToFirstUnanswered() => goTo(firstUnansweredIndex());

  /// Mengembalikan salinan jawaban dan menutup sesi bila seluruh soal terisi.
  /// Mengembalikan `null` bila masih ada soal kosong atau sesi sudah selesai.
  List<int?>? tryFinish() {
    if (_finished || isEmpty || unansweredCount > 0) return null;
    _finished = true;
    _timer?.cancel();
    if (!_disposed) notifyListeners();
    return List<int?>.from(_answers);
  }

  /// Membatalkan sesi saat pengguna keluar sebelum mengumpulkan.
  void cancelSession() {
    if (_finished) return;
    _finished = true;
    _timer?.cancel();
    if (!_disposed) notifyListeners();
  }

  void _onTick() {
    if (_disposed || _finished) return;
    final Duration next = timeLeft.value - const Duration(seconds: 1);
    timeLeft.value = next < Duration.zero ? Duration.zero : next;
    if (timeLeft.value <= Duration.zero) {
      _timer?.cancel();
      if (unansweredCount > 0) {
        onTimeoutWithUnanswered?.call();
      } else {
        final List<int?>? result = tryFinish();
        if (result != null) {
          onAutoSubmit?.call(result);
        }
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    timeLeft.dispose();
    super.dispose();
  }
}
