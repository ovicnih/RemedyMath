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

  /// Kurva mengalir lebih lembut untuk transisi rute & koreografi masuk.
  static const Curve easeSmooth = Cubic(0.22, 1.0, 0.36, 1.0);

  /// Kurva alir rute & bento dengan deselerasi panjang dan mulus.
  static const Curve easePageFlow = Cubic(0.18, 1.0, 0.30, 1.0);

  /// Kurva slide tab santai dengan deselerasi lebih rata agar terlihat jelas.
  static const Curve easeTabSlide = Curves.easeOutCubic;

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
    stiffness: 480.0,
    damping: 38.0,
  );

  /// Spatial spring dengan sedikit pantulan hidup untuk momen selebrasi.
  static const SpringDescription spatialCelebration = SpringDescription(
    mass: 1.0,
    stiffness: 320.0,
    damping: 18.0,
  );

  /// Pegas terkendali untuk viewport dual-layer perpindahan tab RootShell.
  static const SpringDescription spatialTab = SpringDescription(
    mass: 1.0,
    stiffness: 220.0,
    damping: 27.0,
  );

  /// Pegas kenyal presisi untuk pill dock mengambang AppBottomNav.
  static const SpringDescription spatialDock = SpringDescription(
    mass: 1.0,
    stiffness: 240.0,
    damping: 25.0,
  );

  /// Pegas taktil berkarakter untuk rilis stempel tombol & kartu Neo-Brutalist.
  static const SpringDescription spatialTactile = SpringDescription(
    mass: 1.0,
    stiffness: 420.0,
    damping: 26.0,
  );

  // --- Durations ----------------------------------------------------------

  /// Fase tekan tombol/kartu — cepat & taktil.
  static const Duration pressDown = Duration(milliseconds: 75);

  /// Fase lepas fallback tombol/kartu.
  static const Duration pressUp = Duration(milliseconds: 170);

  /// Transisi warna opsi jawaban & kartu state.
  static const Duration optionSelect = Duration(milliseconds: 170);

  /// Pergantian tab pada floating bottom dock (pill slide).
  static const Duration tabSwitch = Duration(milliseconds: 480);

  /// Geser isi tab selaras sliding dock tanpa saveLayer.
  static const Duration tabSnap = Duration(milliseconds: 520);

  /// Perpindahan antar-soal kuis.
  static const Duration questionSwap = Duration(milliseconds: 280);

  /// Swap status badge / konten kecil.
  static const Duration stateSwap = Duration(milliseconds: 220);

  /// Durasi perubahan warna chip timer kuis saat <= 60 detik.
  static const Duration timerColor = Duration(milliseconds: 240);

  /// Animasi unlock gerbang post-test saat video selesai.
  static const Duration unlockReveal = Duration(milliseconds: 280);

  /// Entrance kartu Bento / onboarding pertama kali muncul dengan stagger.
  static const Duration reveal = Duration(milliseconds: 380);

  /// Jeda stagger per kelompok kartu (non-blocking).
  static const Duration staggerStep = Duration(milliseconds: 55);

  /// Animasi isi progress bar & count-up angka stat.
  static const Duration progressFill = Duration(milliseconds: 420);

  /// Ledakan partikel geometris satu kali jalan saat lulus post-test.
  static const Duration celebration = Duration(milliseconds: 650);

  /// Transisi perpindahan root OnboardingPage <-> RootShell (Neo-Brutal Sheet Rise).
  static const Duration rootSwitch = Duration(milliseconds: 420);

  // --- Entry Motion Varian A (0.4x Slow-Mo ~3.0s) -------------------------

  /// Durasi total koreografi masuk User Baru (Splash -> Auth Gate).
  static const Duration entryAuthTotal = Duration(milliseconds: 3750);

  /// Durasi total koreografi masuk User Lama (Splash -> Beranda Asli).
  static const Duration entryDashTotal = Duration(milliseconds: 2950);

  /// Jeda stagger antar-blok konten saat Sheet Rise berlangsung.
  static const Duration entryStaggerStep = Duration(milliseconds: 138);

  /// Durasi opacity elemen stagger masuk.
  static const Duration entryRevealOpacity = Duration(milliseconds: 850);

  /// Durasi slide vertikal elemen stagger masuk.
  static const Duration entryRevealSlide = Duration(milliseconds: 1050);

  /// Durasi dorong naik Neo-Brutal Sheet dari bawah ke posisi target.
  static const Duration entrySheetRise = Duration(milliseconds: 1350);

  /// Durasi meratakan radius & border sheet saat mendarat penuh di Beranda.
  static const Duration entryBorderFlatten = Duration(milliseconds: 450);

  /// Angkat bayangan Neo-Brutalist saat field input mendapat fokus.
  static const Duration focusLift = Duration(milliseconds: 170);

  /// Osilasi getar horisontal teredam saat validasi form gagal.
  static const Duration errorShake = Duration(milliseconds: 360);

  /// Animasi snap tombol kontrol zoom/reset di CropPage.
  static const Duration cropSnap = Duration(milliseconds: 240);

  /// Transisi rute halaman maju (Neo-Brutal Sheet Rise seragam, 60/120fps Android).
  static const Duration routeForward = Duration(milliseconds: 380);

  /// Transisi rute halaman kembali.
  static const Duration routeReverse = Duration(milliseconds: 300);

  /// Transisi rute halaman default.
  static const Duration pageTransition = Duration(milliseconds: 380);

  // --- Helpers ------------------------------------------------------------

  static bool isReduced(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  static Duration of(BuildContext context, Duration duration) =>
      isReduced(context) ? Duration.zero : duration;
}
