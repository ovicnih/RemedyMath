import 'package:flutter/material.dart';

/// Palet warna RemedyMath — gaya #77 Neo-Brutalism (Mobile) × Bento Box Grid.
///
/// Latar krem hangat `#FFFDF5`, permukaan putih kontras, tinta hampir hitam
/// `#141414`, serta aksen pop-art hangat yang dikontrol agar tetap nyaman
/// dibaca dan memenuhi kontras WCAG AA (`test/contrast_test.dart`).
class AppColors {
  const AppColors._();

  /// Latar aplikasi — krem hangat (Neo-Brutalism Mobile).
  static const Color background = Color(0xFFFFFDF5);

  /// Kartu utama, tombol sekunder, track progress aktif.
  static const Color surface = Color(0xFFFFFFFF);

  /// Permukaan sekunder hangat untuk strip ringkasan, slot kosong, dan track.
  static const Color surfaceWarm = Color(0xFFF5F0E1);

  /// Tinta utama — seluruh teks token, border tegas, dan bayangan tajam.
  static const Color ink = Color(0xFF141414);

  /// Tinta sekunder hangat untuk metadata & subjudul (rasio 7.92:1 vs krem).
  static const Color inkMuted = Color(0xFF52504A);

  /// Kuning mentega pop-art — hero CTA, nav aktif, eyebrow utama.
  static const Color accentYellow = Color(0xFFFFD93D);

  /// Coral-pink hangat — avatar, titik wordmark, kartu akar masalah.
  static const Color accentPink = Color(0xFFFF7A8A);

  /// Biru langit editorial — kartu IRT θ, metrik analitik.
  static const Color accentBlue = Color(0xFF80C4FF);

  /// Hijau mint segar — ketuntasan, timer normal, solusi tepat.
  static const Color accentGreen = Color(0xFF7EE8A8);

  /// Ungu lembut — stiker kelas, kartu skor ringkas, badge info.
  static const Color accentViolet = Color(0xFFC4B5FD);

  /// Persik hangat — kartu equalizer IRT θ di masonry Bento.
  static const Color accentPeach = Color(0xFFFFD8B8);

  /// Border radio tidak aktif saja (kontras >= 3.0 terhadap surface).
  static const Color radioBorder = Color(0xFF6E6A60);

  // --- Merek Tombol Auth (Google G multi-warna) ---------------------------
  static const Color googleBlue = Color(0xFF4285F4);
  static const Color googleGreen = Color(0xFF34A853);
  static const Color googleYellow = Color(0xFFFBBC05);
  static const Color googleRed = Color(0xFFEA4335);

  // --- Logo RemedyMath ---------------------------------------------------
  static const Color logoLime = Color(0xFFE2F16D);
  static const Color logoCounter = Color(0xFFF6F5F1);
}
