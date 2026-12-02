import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/app_sizes.dart';
import '../../core/app_text_styles.dart';
import '../../models/models.dart';
import 'neo_card.dart';

/// Kartu "Poin Kunci Ketuntasan" berisi daftar poin.
///
/// Mengikuti kaidah 60-30-10 Neo-Brutalism × Bento: kartu luar putih bersih,
/// stempel ikon 28×28 hijau mint, lalu item poin hangat dengan lencana angka
/// fleksibel agar aman di Dynamic Type 1.4x.
class KeyPointList extends StatelessWidget {
  const KeyPointList({
    super.key,
    required this.points,
    this.title = 'Poin Kunci Ketuntasan',
    this.trailing,
  });

  /// Daftar poin dari model. Boleh kosong — widget lalu menampilkan
  /// pesan kosong, bukan crash.
  final List<KeyPoint> points;

  /// Judul kartu.
  final String title;

  /// Widget opsional di kanan judul, mis. `Pill`.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return NeoCard(
      color: AppColors.surface,
      padding: const EdgeInsets.all(AppSizes.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.accentGreen,
                  borderRadius: AppSizes.radius(AppSizes.radiusChip),
                  border: Border.all(
                    color: AppColors.ink,
                    width: AppSizes.borderThin,
                  ),
                ),
                child: const Icon(
                  Icons.lightbulb_rounded,
                  size: 16,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(width: AppSizes.spaceSm),
              Expanded(child: Text(title, style: AppTextStyles.titleMd)),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: AppSizes.spaceMd),
          if (points.isEmpty)
            Text(
              'Belum ada poin kunci untuk konsep ini.',
              style: AppTextStyles.bodyMd.copyWith(color: AppColors.inkMuted),
            )
          else
            for (int i = 0; i < points.length; i++) ...<Widget>[
              KeyPointTile(point: points[i], number: i + 1),
              if (i < points.length - 1) const SizedBox(height: AppSizes.spaceSm),
            ],
        ],
      ),
    );
  }
}

/// Satu poin: kartu hangat radius 10, border 2 px, padding 12, badge
/// nomor/centang fleksibel + judul + detail.
class KeyPointTile extends StatelessWidget {
  const KeyPointTile({super.key, required this.point, this.number});

  /// Data satu poin dari [ConceptNode.keyPoints].
  final KeyPoint point;

  /// Nomor urut opsional untuk memperkuat scanability.
  final int? number;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.spaceMd),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: AppSizes.radius(AppSizes.radiusChip),
        border: Border.all(color: AppColors.ink, width: AppSizes.borderThin),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.accentGreen,
                borderRadius: AppSizes.radius(6),
                border: Border.all(
                  color: AppColors.ink,
                  width: AppSizes.borderThin,
                ),
              ),
              child: number != null
                  ? Text(
                      '$number',
                      style: AppTextStyles.caption.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    )
                  : const Icon(
                      Icons.check_rounded,
                      size: 15,
                      color: AppColors.ink,
                    ),
            ),
          ),
          const SizedBox(width: AppSizes.spaceMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(point.title, style: AppTextStyles.titleSm),
                const SizedBox(height: AppSizes.spaceXs),
                Text(
                  point.detail,
                  style: AppTextStyles.bodyMd.copyWith(
                    color: AppColors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
