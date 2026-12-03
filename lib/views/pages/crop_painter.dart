part of 'crop_page.dart';

class _ErrorPane extends StatelessWidget {
  const _ErrorPane({required this.message, required this.onBack});

  final String message;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.spaceXl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: EmptyState(
            icon: Icons.image_not_supported_outlined,
            title: 'Gambar tidak dapat dimuat',
            message: message,
            action: NeoButton(
              expand: true,
              color: AppColors.accentYellow,
              icon: Icons.arrow_back_rounded,
              label: 'Kembali',
              onPressed: onBack,
            ),
          ),
        ),
      ),
    );
  }
}

/// Overlay crop 1:1 Neo-Brutalist: area luar gelap + panduan lingkaran avatar
/// + bingkai putih beroutline gelap + sudut kuning.
class _CropMask extends CustomPainter {
  const _CropMask({required this.frame});

  final Rect frame;

  static final Paint _dimPaint = Paint()
    ..color = AppColors.ink.withValues(alpha: 0.62);
  static final Paint _outlineBackPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 5
    ..color = AppColors.ink.withValues(alpha: 0.45);
  static final Paint _borderPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3
    ..color = AppColors.surface;
  static final Paint _circleGuidePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5
    ..color = AppColors.surface.withValues(alpha: 0.55);
  static final Paint _cornerPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.square
    ..strokeWidth = 4
    ..color = AppColors.accentYellow;
  static final Paint _guidePaint = Paint()
    ..color = AppColors.surface.withValues(alpha: 0.35)
    ..strokeWidth = 1;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect area = Offset.zero & size;

    final Path dim = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(area)
      ..addRect(frame);
    canvas.drawPath(dim, _dimPaint);

    // Bingkai luar + panduan lingkaran avatar supaya terpotong jelas di foto terang.
    canvas.drawRect(frame, _outlineBackPaint);
    canvas.drawRect(frame, _borderPaint);
    canvas.drawCircle(frame.center, frame.width / 2, _circleGuidePaint);

    // Garis bantu tengah.
    canvas.drawLine(
      Offset(frame.center.dx, frame.top),
      Offset(frame.center.dx, frame.bottom),
      _guidePaint,
    );
    canvas.drawLine(
      Offset(frame.left, frame.center.dy),
      Offset(frame.right, frame.center.dy),
      _guidePaint,
    );

    // Siku aksen kuning di keempat sudut bingkai.
    const double cLen = 16;
    canvas.drawLine(
      frame.topLeft,
      frame.topLeft + const Offset(cLen, 0),
      _cornerPaint,
    );
    canvas.drawLine(
      frame.topLeft,
      frame.topLeft + const Offset(0, cLen),
      _cornerPaint,
    );
    canvas.drawLine(
      frame.topRight,
      frame.topRight - const Offset(cLen, 0),
      _cornerPaint,
    );
    canvas.drawLine(
      frame.topRight,
      frame.topRight + const Offset(0, cLen),
      _cornerPaint,
    );
    canvas.drawLine(
      frame.bottomLeft,
      frame.bottomLeft + const Offset(cLen, 0),
      _cornerPaint,
    );
    canvas.drawLine(
      frame.bottomLeft,
      frame.bottomLeft - const Offset(0, cLen),
      _cornerPaint,
    );
    canvas.drawLine(
      frame.bottomRight,
      frame.bottomRight - const Offset(cLen, 0),
      _cornerPaint,
    );
    canvas.drawLine(
      frame.bottomRight,
      frame.bottomRight - const Offset(0, cLen),
      _cornerPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CropMask old) => old.frame != frame;
}
