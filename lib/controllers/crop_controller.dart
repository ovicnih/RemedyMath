import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/material.dart';

import '../services/profile_image_service.dart';

class _CropIsolateTask {
  const _CropIsolateTask(this.bytes, this.region);

  final Uint8List bytes;
  final CropRegion region;
}

Uint8List _cropInIsolate(_CropIsolateTask task) =>
    ProfileImageService.cropRect(task.bytes, task.region);

/// State manager & kalkulator geometri crop 1:1 untuk [CropPage].
///
/// Seluruh perhitungan skala, batas geser (*clamp*), pemetaan area sumber,
/// dan pemrosesan gambar di isolate (`compute`) dipisahkan dari widget UI
/// tanpa mutasi state di dalam `LayoutBuilder`.
class CropController extends ChangeNotifier {
  CropController({required List<int> rawBytes})
      : imageBytes = Uint8List.fromList(rawBytes) {
    try {
      dims = ProfileImageService.imageSize(imageBytes);
    } on ArgumentError {
      error = 'Format gambar tidak dikenali';
    }
  }

  static const double frameRatio = 0.83;
  static const double maxZoom = 4.0;
  static const int _isolatePixelThreshold = 65536;

  final Uint8List imageBytes;

  ImageSize? dims;
  String? error;

  double? _scale;
  Offset _offset = Offset.zero;

  double _baseScale = 1.0;
  Offset _startFocal = Offset.zero;
  Offset _baseOffset = Offset.zero;
  Offset? _prevFocal;
  int _lastPointerCount = 0;

  double frameSide(double side) => side * frameRatio;

  double coverScale(double side) {
    final ImageSize? d = dims;
    if (d == null || side <= 0) return 1.0;
    final double f = frameSide(side);
    return max(f / d.width, f / d.height);
  }

  Rect frameRect(double side) {
    final double f = frameSide(side);
    return Rect.fromCenter(
      center: Offset(side / 2, side / 2),
      width: f,
      height: f,
    );
  }

  double scaleFor(double side) {
    final double cover = coverScale(side);
    final double raw = _scale ?? cover;
    return raw.clamp(cover, cover * maxZoom);
  }

  Offset offsetFor(double side) {
    final ImageSize? d = dims;
    if (d == null || side <= 0) return Offset.zero;
    return _clampOffset(_offset, scaleFor(side), side, d);
  }

  bool canZoomIn(double side) {
    if (dims == null || side <= 0) return false;
    return scaleFor(side) < coverScale(side) * maxZoom - 1e-4;
  }

  bool canZoomOut(double side) {
    if (dims == null || side <= 0) return false;
    return scaleFor(side) > coverScale(side) + 1e-4;
  }

  void zoomBy(double factor, double side) {
    final ImageSize? d = dims;
    if (d == null || side <= 0 || factor <= 0) return;
    final double cover = coverScale(side);
    final double nextScale = (scaleFor(side) * factor).clamp(cover, cover * maxZoom);
    _scale = nextScale;
    _offset = _clampOffset(_offset, nextScale, side, d);
    notifyListeners();
  }

  Offset _clampOffset(
    Offset candidate,
    double scale,
    double side,
    ImageSize d,
  ) {
    final double f = frameSide(side);
    final double halfW = d.width * scale / 2;
    final double halfH = d.height * scale / 2;
    final double frameHalf = f / 2;
    final double maxDx = max(0.0, halfW - frameHalf);
    final double maxDy = max(0.0, halfH - frameHalf);
    return Offset(
      candidate.dx.clamp(-maxDx, maxDx),
      candidate.dy.clamp(-maxDy, maxDy),
    );
  }

  void onScaleStart(ScaleStartDetails details, double side) {
    _baseScale = scaleFor(side);
    _baseOffset = offsetFor(side);
    _startFocal = details.localFocalPoint;
    _prevFocal = details.localFocalPoint;
    _lastPointerCount = details.pointerCount;
  }

  void onScaleUpdate(ScaleUpdateDetails details, double side) {
    final ImageSize? d = dims;
    if (d == null || side <= 0) return;

    if (details.pointerCount != _lastPointerCount) {
      _lastPointerCount = details.pointerCount;
      _baseScale = scaleFor(side);
      _baseOffset = offsetFor(side);
      _startFocal = details.localFocalPoint;
      _prevFocal = details.localFocalPoint;
    }

    final double cover = coverScale(side);
    double nextScale = scaleFor(side);
    Offset nextOffset = offsetFor(side);

    if (details.scale != 1.0 && details.pointerCount > 1) {
      final double targetScale =
          (_baseScale * details.scale).clamp(cover, cover * maxZoom);
      final Offset center = Offset(side / 2, side / 2);
      final Offset focalInImage =
          (_startFocal - (center + _baseOffset)) / _baseScale;
      nextScale = targetScale;
      nextOffset = details.localFocalPoint - focalInImage * nextScale - center;
    } else {
      final Offset delta = _prevFocal == null
          ? Offset.zero
          : details.localFocalPoint - _prevFocal!;
      nextOffset += delta;
    }

    _scale = nextScale.clamp(cover, cover * maxZoom);
    _offset = _clampOffset(nextOffset, _scale!, side, d);
    _prevFocal = details.localFocalPoint;
    notifyListeners();
  }

  void onScaleEnd() {
    _prevFocal = null;
    _lastPointerCount = 0;
  }

  void fitToFrame(double side) {
    final ImageSize? d = dims;
    if (d == null) return;
    _scale = coverScale(side);
    _offset = _clampOffset(Offset.zero, _scale!, side, d);
    notifyListeners();
  }

  void centerOnFrame(double side) {
    final ImageSize? d = dims;
    if (d == null) return;
    final double currentScale = scaleFor(side);
    _scale = currentScale;
    _offset = _clampOffset(Offset.zero, currentScale, side, d);
    notifyListeners();
  }

  /// Sinkronkan posisi visual saat animasi tombol diinterupsi gestur jari
  /// agar tidak terjadi lompatan ke pose target.
  void syncVisualPose(double scale, Offset offset, double side) {
    final ImageSize? d = dims;
    if (d == null || side <= 0) return;
    final double cover = coverScale(side);
    final double clampedScale = scale.clamp(cover, cover * maxZoom);
    _scale = clampedScale;
    _offset = _clampOffset(offset, clampedScale, side, d);
  }

  CropRegion? regionFor(double side) {
    final ImageSize? d = dims;
    if (d == null || side <= 0) return null;
    final double f = frameSide(side);
    final double s = scaleFor(side);
    final Offset off = offsetFor(side);
    final int srcSize = (f / s).round();
    final double srcLeft = d.width / 2 - (f / 2 + off.dx) / s;
    final double srcTop = d.height / 2 - (f / 2 + off.dy) / s;
    final int x = srcLeft.round().clamp(0, d.width - 1);
    final int y = srcTop.round().clamp(0, d.height - 1);
    final int maxW = d.width - x;
    final int maxH = d.height - y;
    final int size = srcSize.clamp(1, min(maxW, maxH));
    return CropRegion(x: x, y: y, size: size);
  }

  Uint8List? cropNow(double side) {
    final CropRegion? region = regionFor(side);
    if (region == null) return null;
    return ProfileImageService.cropRect(imageBytes, region);
  }

  /// Memotong foto secara asinkron menggunakan isolate terpisah (`compute`)
  /// untuk gambar besar agar thread UI tetap responsif.
  Future<Uint8List?> cropAsync(double side) {
    final ImageSize? d = dims;
    final CropRegion? region = regionFor(side);
    if (d == null || region == null) {
      return Future<Uint8List?>.value(null);
    }
    if (d.width * d.height <= _isolatePixelThreshold) {
      return Future<Uint8List?>.value(
        ProfileImageService.cropRect(imageBytes, region),
      );
    }
    return compute(_cropInIsolate, _CropIsolateTask(imageBytes, region));
  }
}
