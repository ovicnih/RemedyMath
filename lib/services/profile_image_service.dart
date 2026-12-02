import 'dart:convert';
import 'dart:io' show File;
import 'dart:math' show max;
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart' show FileImage;
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

/// Ukuran gambar dalam piksel — dipakai layar crop untuk menghitung
/// skala awal dan batas geser.
class ImageSize {
  const ImageSize(this.width, this.height);
  final int width;
  final int height;
}

/// Area persegi (1:1) terpilih di layar crop, dalam koordinat piksel
/// gambar sumber.
class CropRegion {
  const CropRegion({
    required this.x,
    required this.y,
    required this.size,
  });
  final int x;
  final int y;
  final int size;
}

/// Hasil pemilihan foto dari galeri berupa byte mentah dan path sumber.
class PickedProfilePhoto {
  const PickedProfilePhoto({
    required this.rawBytes,
    required this.originalPath,
  });

  final List<int> rawBytes;
  final String originalPath;
}

/// Layanan pengolahan dan penyimpanan foto profil.
///
/// Seluruh akses `ImagePicker`, file I/O lokal, encoding base64 Web, dan
/// cache eviction berada di sini agar widget UI tetap bersih (`AGENTS.md §3`).
class ProfileImageService {
  const ProfileImageService._();

  static const int outputSize = 512;
  static const int jpegQuality = 85;

  /// Membuka pemilih gambar galeri dengan batas ukuran pratinjau ringan.
  static Future<PickedProfilePhoto?> pickFromGallery({
    ImagePicker? picker,
  }) async {
    final ImagePicker resolved = picker ?? ImagePicker();
    final XFile? image = await resolved.pickImage(
      source: ImageSource.gallery,
      maxWidth: 2048,
      maxHeight: 2048,
      imageQuality: 90,
    );
    if (image == null) return null;
    final List<int> raw = await image.readAsBytes();
    return PickedProfilePhoto(rawBytes: raw, originalPath: image.path);
  }

  /// Menyimpan byte hasil crop ke storage sesuai platform dan mengembalikan
  /// string path/data untuk disimpan ke [UserProfile.photoPath].
  static Future<String> persistCroppedBytes({
    required Uint8List bytes,
    required String originalPath,
  }) async {
    if (kIsWeb) {
      return base64Encode(bytes);
    }
    final String outPath = croppedFilePath(originalPath);
    final File outFile = File(outPath);
    await outFile.writeAsBytes(bytes);
    await evictCachedPath(outPath);
    return outPath;
  }

  /// Fallback penyimpanan ketika format gambar gagal didecode oleh editor crop.
  static Future<String> persistRawFallback({
    required List<int> rawBytes,
    required String originalPath,
  }) async {
    if (kIsWeb) {
      return base64Encode(rawBytes);
    }
    return originalPath;
  }

  /// Membersihkan cache gambar lokal (no-op di Web atau path kosong).
  static Future<void> evictCachedPath(String? photoPath) async {
    if (kIsWeb || photoPath == null || photoPath.isEmpty) return;
    try {
      await FileImage(File(photoPath)).evict();
    } catch (_) {}
  }

  /// Menghasilkan inisial profil secara aman dari input nama (anti-RangeError
  /// saat string hanya berisi spasi).
  static String safeInitials(String rawName, {String fallback = '?'}) {
    final String trimmed = rawName.trim();
    if (trimmed.isEmpty) return fallback;
    final List<String> parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts.first[0].toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  /// Ambil ukuran gambar tanpa kerja encode (untuk layar crop).
  ///
  /// Melempar [ArgumentError] bila format tidak dikenali.
  static ImageSize imageSize(List<int> rawBytes) {
    final img.Image? decoded =
        img.decodeImage(Uint8List.fromList(rawBytes));
    if (decoded == null) {
      throw ArgumentError.value(
        rawBytes.length,
        'rawBytes',
        'Format gambar tidak dikenali',
      );
    }
    return ImageSize(decoded.width, decoded.height);
  }

  /// Region baseline: crop pusat dari sisi terpendek.
  static CropRegion baseline(ImageSize src) {
    final int side = src.width <= src.height ? src.width : src.height;
    return CropRegion(
      x: (src.width - side) ~/ 2,
      y: (src.height - side) ~/ 2,
      size: side,
    );
  }

  /// Potong tepat [region] dari gambar lalu keluarkan JPEG persegi 512×512.
  static Uint8List cropRect(List<int> rawBytes, CropRegion region) {
    final img.Image? decoded =
        img.decodeImage(Uint8List.fromList(rawBytes));
    if (decoded == null) {
      throw ArgumentError.value(
        rawBytes.length,
        'rawBytes',
        'Format gambar tidak dikenali',
      );
    }
    final int x = region.x.clamp(0, decoded.width - 1);
    final int y = region.y.clamp(0, decoded.height - 1);
    final int maxSide =
        (decoded.width - x) < (decoded.height - y)
            ? (decoded.width - x)
            : (decoded.height - y);
    final int size =
        region.size <= 0 ? 1 : (region.size > maxSide ? maxSide : region.size);
    final img.Image cropped = img.copyCrop(
      decoded,
      x: x,
      y: y,
      width: size,
      height: size,
    );
    final img.Image resized = img.copyResize(
      cropped,
      width: outputSize,
      height: outputSize,
      interpolation: img.Interpolation.nearest,
    );
    return img.encodeJpg(resized, quality: jpegQuality);
  }

  /// Jalan pintas [cropRect] berisi region [baseline]: crop pusat.
  static Uint8List cropSquare(List<int> rawBytes) {
    final ImageSize dims = imageSize(rawBytes);
    return cropRect(rawBytes, baseline(dims));
  }

  /// Path file keluaran `<nama>_crop.jpg` di folder yang sama dengan file asli.
  static String croppedFilePath(String originalPath) {
    final int sep = max(
      originalPath.lastIndexOf('/'),
      originalPath.lastIndexOf('\\'),
    );
    final int dot = originalPath.lastIndexOf('.');
    final String stem =
        dot > sep + 1 ? originalPath.substring(0, dot) : originalPath;
    return '${stem}_crop.jpg';
  }
}
