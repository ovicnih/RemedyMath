import 'package:flutter/material.dart';

/// Token gerak, spring physics, & kurva animasi RemedyMath.
///
/// Seluruh durasi berada dalam budget UI (< 300ms untuk kontrol interaktif)
/// dan menghormati preferensi aksesibilitas [MediaQuery.disableAnimationsOf].
class AppMotion {
  const AppMotion._();

  // --- Curves -------------------------------------------------------------

  /// Strong ease-out untuk elemen masuk, tombol, dan tab dock.
  static const Curve easeOut = Cubic(0.23, 1.0, 0.32, 1.0);

  /// Strong ease-in-out untuk pergeseran di dalam layar.
  static const Curve easeInOut = Cubic(0.77, 0.0, 0.175, 1.0);

  /// Kurva laci / modal / sheet ala iOS.
  static const Curve easeDrawer = Cubic(0.32, 0.72, 0.0, 1.0);

  /// Sedikit pantulan untuk momen selebrasi / pop-art badge.
  static const Curve springSnap = Curves.easeOutBack;

  // --- Spring Physics (M3 Expressive × Tactile Neo-Brutalism) -------------

  /// Spatial spring responsif (critically damped, tanpa ekor overshoot tersembunyi)
  /// untuk rilis tombol/kartu.
  static const SpringDescription spatialSnappy = SpringDescription(
    mass: 1.0,
    stiffness: 520.0,
    damping: 46.0,
  );

  /// Spatial spring dengan sedikit pantulan hidup untuk momen selebrasi.
  static const SpringDescription spatialCelebration = SpringDescription(
    mass: 1.0,
    stiffness: 320.0,
    damping: 18.0,
  );

  // --- Durations ----------------------------------------------------------

  /// Fase tekan tombol/kartu — sangat cepat agar terasa responsif.
  static const Duration pressDown = Duration(milliseconds: 70);

  /// Fase lepas fallback tombol/kartu.
  static const Duration pressUp = Duration(milliseconds: 140);

  /// Transisi warna opsi jawaban & kartu state.
  static const Duration optionSelect = Duration(milliseconds: 140);

  /// Pergantian tab pada floating bottom dock.
  static const Duration tabSwitch = Duration(milliseconds: 180);

  /// Perpindahan antar-soal kuis.
  static const Duration questionSwap = Duration(milliseconds: 180);

  /// Swap status badge / konten kecil.
  static const Duration stateSwap = Duration(milliseconds: 200);

  /// Animasi unlock gerbang post-test saat video selesai.
  static const Duration unlockReveal = Duration(milliseconds: 240);

  /// Entrance kartu Bento pertama kali muncul.
  static const Duration reveal = Duration(milliseconds: 260);

  /// Jeda stagger per kelompok kartu Bento (non-blocking).
  static const Duration staggerStep = Duration(milliseconds: 45);

  /// Animasi isi progress bar & count-up angka stat.
  static const Duration progressFill = Duration(milliseconds: 420);

  /// Ledakan partikel geometris satu kali jalan saat lulus post-test.
  static const Duration celebration = Duration(milliseconds: 650);

  /// Transisi rute halaman maju (cepat & terarah).
  static const Duration routeForward = Duration(milliseconds: 220);

  /// Transisi rute halaman kembali.
  static const Duration routeReverse = Duration(milliseconds: 180);

  /// Transisi rute halaman default.
  static const Duration pageTransition = Duration(milliseconds: 220);

  // --- Helpers ------------------------------------------------------------

  static bool isReduced(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  static Duration of(BuildContext context, Duration duration) =>
      isReduced(context) ? Duration.zero : duration;
}
