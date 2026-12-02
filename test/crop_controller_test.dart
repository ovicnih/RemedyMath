import 'dart:typed_data';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'package:remedy_math/controllers/crop_controller.dart';
import 'package:remedy_math/services/profile_image_service.dart';

Uint8List _widePng({int width = 200, int height = 100}) {
  final img.Image pic = img.Image(width: width, height: height);
  img.fill(pic, color: img.ColorRgb8(255, 255, 255));
  final int x1 = (width * 0.45).round();
  final int x2 = (width * 0.55).round();
  img.fillRect(
    pic,
    x1: x1,
    y1: 0,
    x2: x2,
    y2: height - 1,
    color: img.ColorRgb8(200, 30, 30),
  );
  return Uint8List.fromList(img.encodePng(pic));
}

void main() {
  test('ProfileImageService.safeInitials menangani spasi tanpa RangeError', () {
    expect(ProfileImageService.safeInitials('   '), '?');
    expect(ProfileImageService.safeInitials('', fallback: 'X'), 'X');
    expect(ProfileImageService.safeInitials('  nadia putri '), 'NP');
    expect(ProfileImageService.safeInitials('budi'), 'B');
  });

  test('ProfileImageService.croppedFilePath tidak memotong titik pada folder', () {
    expect(
      ProfileImageService.croppedFilePath(
        '/data/user/0/com.remedymath.app/cache/photo_no_ext',
      ),
      '/data/user/0/com.remedymath.app/cache/photo_no_ext_crop.jpg',
    );
    expect(
      ProfileImageService.croppedFilePath(
        r'C:\Users\demo.user\Pictures\avatar.png',
      ),
      r'C:\Users\demo.user\Pictures\avatar_crop.jpg',
    );
  });

  test('CropController memuat dimensi gambar valid dan menolak byte rusak', () {
    final CropController ok = CropController(rawBytes: _widePng());
    addTearDown(ok.dispose);
    expect(ok.error, isNull);
    expect(ok.dims?.width, 200);
    expect(ok.dims?.height, 100);

    final CropController bad = CropController(rawBytes: <int>[1, 2, 3, 4]);
    addTearDown(bad.dispose);
    expect(bad.error, isNotNull);
    expect(bad.dims, isNull);
    expect(bad.cropNow(300), isNull);
  });

  test('CropController clamp offset geser dan memotong 512x512', () {
    final CropController c = CropController(rawBytes: _widePng());
    addTearDown(c.dispose);
    const double side = 300;

    c.onScaleStart(
      ScaleStartDetails(localFocalPoint: const Offset(150, 150), pointerCount: 1),
      side,
    );
    c.onScaleUpdate(
      ScaleUpdateDetails(localFocalPoint: const Offset(-250, 150), pointerCount: 1),
      side,
    );
    c.onScaleEnd();

    // Setelah digeser kiri ekstrem, cropNow tidak lagi mengambil stripe merah tengah.
    final Uint8List? shifted = c.cropNow(side);
    expect(shifted, isNotNull);
    final img.Image shiftedImg = img.decodeImage(shifted!)!;
    expect(shiftedImg.width, 512);
    expect(shiftedImg.getPixel(256, 256).r, closeTo(255, 3));

    // centerOnFrame mengembalikan ke stripe merah tengah.
    c.centerOnFrame(side);
    final Uint8List? centered = c.cropNow(side);
    expect(centered, isNotNull);
    final img.Image centeredImg = img.decodeImage(centered!)!;
    expect(centeredImg.getPixel(256, 256).r, closeTo(200, 3));
  });

  test('CropController.zoomBy dan cropAsync isolate bekerja sesuai batas', () async {
    final CropController c = CropController(
      rawBytes: _widePng(width: 400, height: 300),
    );
    addTearDown(c.dispose);
    const double side = 300;

    expect(c.canZoomOut(side), isFalse);
    expect(c.canZoomIn(side), isTrue);

    c.zoomBy(1.5, side);
    expect(c.canZoomOut(side), isTrue);

    final Uint8List? cropped = await c.cropAsync(side);
    expect(cropped, isNotNull);
    final img.Image out = img.decodeImage(cropped!)!;
    expect(out.width, 512);
    expect(out.height, 512);
    expect(out.getPixel(256, 256).r, closeTo(200, 3));
  });
}
