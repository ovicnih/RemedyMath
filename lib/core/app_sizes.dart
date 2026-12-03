import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Token bentuk, border, bayangan tajam, dan spasi — Neo-Brutalism × Bento.
class AppSizes {
  const AppSizes._();

  // --- Radius -------------------------------------------------------------

  /// Sudut kartu Bento utama.
  static const double radiusCard = 16;

  /// Sudut chip, eyebrow, badge kelas, dan kotak ikon stamp.
  static const double radiusChip = 10;

  /// Sudut dock navigasi melayang.
  static const double radiusDock = 22;

  /// Sudut atas sheet transisi & Auth Gate Neo-Brutalist.
  static const double radiusSheet = 28;

  /// Sudut kapsul penuh untuk pill dan progress bar.
  static const double radiusPill = 999;

  /// Sudut siku-siku.
  static const double radiusSquare = 0;

  // --- Border -------------------------------------------------------------

  /// Border luar sheet Neo-Brutalist (top/left/right saat transisi).
  static const double borderSheet = 3;

  /// Border utama kartu, tombol, dock, avatar.
  static const double borderThick = 2.5;

  /// Border sekunder chip, eyebrow, badge ikon, kartu netral.
  static const double borderThin = 2;

  /// Border hairline (radio nonaktif / pembatas ringan).
  static const double borderHairline = 1;

  // --- Bayangan tajam -----------------------------------------------------

  /// Offset bayangan standar kartu dan tombol.
  static const Offset shadowOffset = Offset(4, 4);

  /// Offset bayangan ringkas untuk sticker pill dan kotak ikon.
  static const Offset shadowSmallOffset = Offset(2.5, 2.5);

  /// Offset bayangan logo.
  static const Offset shadowLogo = Offset(3, 3);

  /// Offset bayangan hero / art card.
  static const Offset shadowArt = Offset(5, 5);

  /// Neo-Brutalism tidak memakai blur.
  static const double shadowBlur = 0;

  /// Neo-Brutalism tidak memakai spread.
  static const double shadowSpread = 0;

  // --- Spasi (ritme 4/8 dp) -----------------------------------------------

  static const double spaceXs = 4;
  static const double spaceSm = 8;
  static const double spaceMd = 12;
  static const double spaceLg = 16;
  static const double spaceXl = 24;
  static const double space2xl = 32;

  // --- Helper -------------------------------------------------------------

  static List<BoxShadow> shadow({Offset? offset}) => <BoxShadow>[
        BoxShadow(
          color: AppColors.ink,
          offset: offset ?? shadowOffset,
          blurRadius: shadowBlur,
          spreadRadius: shadowSpread,
        ),
      ];

  /// Bayangan Offset(4, 4) — bentuk default.
  static List<BoxShadow> get shadowCard => shadow();

  /// Bayangan Offset(2.5, 2.5) — sticker & chip.
  static List<BoxShadow> get shadowSmall => shadow(offset: shadowSmallOffset);

  /// Bayangan Offset(3, 3) — logo.
  static List<BoxShadow> get shadowLogoOffset => shadow(offset: shadowLogo);

  /// Bayangan Offset(5, 5) — hero card.
  static List<BoxShadow> get shadowArtOffset => shadow(offset: shadowArt);

  static BorderRadius radius(double value) => BorderRadius.circular(value);
}
