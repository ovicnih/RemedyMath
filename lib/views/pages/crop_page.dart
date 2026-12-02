import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../controllers/crop_controller.dart';
import '../../core/app_colors.dart';
import '../../core/app_sizes.dart';
import '../../core/app_text_styles.dart';
import '../../services/profile_image_service.dart';
import '../widgets/common.dart';

/// Layar crop foto profil 1:1 (menggunakan [CropController]).
class CropPage extends StatefulWidget {
  const CropPage({super.key, required this.rawBytes});

  final List<int> rawBytes;

  @override
  State<CropPage> createState() => _CropPageState();
}

class _CropPageState extends State<CropPage> {
  late final CropController _controller;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _controller = CropController(rawBytes: widget.rawBytes);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _confirmCrop(double side) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final Uint8List? bytes = await _controller.cropAsync(side);
      if (!mounted) return;
      Navigator.of(context).pop<Uint8List>(bytes);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final double textScale =
        MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 1.5);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: remediAppBar(
        context,
        'Sesuaikan foto',
        showBack: true,
        disableProfileTap: true,
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _controller,
          builder: (BuildContext context, _) {
            if (_controller.error != null) {
              return _ErrorPane(
                message: _controller.error!,
                onBack: () => Navigator.of(context).pop<Uint8List>(null),
              );
            }
            if (_controller.dims == null) {
              return const Center(
                child: CircularProgressIndicator(
                  backgroundColor: AppColors.ink,
                  color: AppColors.accentYellow,
                ),
              );
            }

            return LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final double maxW = constraints.maxWidth;
                final double maxH = constraints.maxHeight;
                final bool shortLandscape = maxW > maxH && maxH < 420;

                if (shortLandscape) {
                  final double controlsW =
                      (maxW * 0.42).clamp(210.0, 280.0);
                  final double side = math.max(
                    120.0,
                    math.min(maxW - controlsW, maxH),
                  );
                  return Row(
                    children: <Widget>[
                      Expanded(child: _buildCanvas(side)),
                      SizedBox(
                        width: controlsW,
                        height: maxH,
                        child: _buildControlsPanel(
                          side,
                          compact: true,
                          horizontalSidePanel: true,
                        ),
                      ),
                    ],
                  );
                }

                final bool compact = maxH < 460;
                final double baseReserve = compact ? 132.0 : 204.0;
                final double maxControlsH = math.min(
                  maxH * 0.48,
                  baseReserve * (1.0 + (textScale - 1.0) * 0.45),
                );
                final double availH = math.max(120.0, maxH - maxControlsH);
                final double side = math.min(maxW, availH);

                return Column(
                  children: <Widget>[
                    Expanded(child: _buildCanvas(side)),
                    ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: maxControlsH),
                      child: _buildControlsPanel(
                        side,
                        compact: compact,
                        horizontalSidePanel: false,
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildCanvas(double side) {
    final ImageSize dims = _controller.dims!;
    final double scale = _controller.scaleFor(side);
    final Offset offset = _controller.offsetFor(side);
    final Rect frame = _controller.frameRect(side);
    final double imgW = dims.width * scale;
    final double imgH = dims.height * scale;

    return Container(
      width: double.infinity,
      height: double.infinity,
      color: AppColors.ink,
      alignment: Alignment.center,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onScaleStart: (ScaleStartDetails d) =>
            _controller.onScaleStart(d, side),
        onScaleUpdate: (ScaleUpdateDetails d) =>
            _controller.onScaleUpdate(d, side),
        onScaleEnd: (_) => _controller.onScaleEnd(),
        child: SizedBox(
          width: side,
          height: side,
          child: ClipRect(
            child: Stack(
              children: <Widget>[
                Positioned(
                  left: side / 2 + offset.dx - imgW / 2,
                  top: side / 2 + offset.dy - imgH / 2,
                  width: imgW,
                  height: imgH,
                  child: Image.memory(
                    _controller.imageBytes,
                    fit: BoxFit.fill,
                    filterQuality: FilterQuality.medium,
                    errorBuilder: (_, __, ___) => const Center(
                      child: Icon(
                        Icons.broken_image_outlined,
                        color: AppColors.surface,
                        size: 40,
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      key: const ValueKey<String>('cropMask'),
                      size: Size.square(side),
                      painter: _CropMask(frame: frame),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildControlsPanel(
    double side, {
    required bool compact,
    required bool horizontalSidePanel,
  }) {
    final bool canOut = _controller.canZoomOut(side);
    final bool canIn = _controller.canZoomIn(side);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: horizontalSidePanel
              ? BorderSide.none
              : const BorderSide(
                  color: AppColors.ink,
                  width: AppSizes.borderThick,
                ),
          left: horizontalSidePanel
              ? const BorderSide(
                  color: AppColors.ink,
                  width: AppSizes.borderThick,
                )
              : BorderSide.none,
        ),
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSizes.spaceLg,
          compact ? AppSizes.spaceSm : AppSizes.spaceMd,
          AppSizes.spaceLg,
          compact ? AppSizes.spaceSm : AppSizes.spaceMd,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (!compact) ...<Widget>[
                  Text(
                    'Geser foto atau cubit (pinch) untuk memperbesar',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.labelSm.copyWith(
                      color: AppColors.inkMuted,
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceSm),
                ],
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: AppSizes.spaceSm,
                  runSpacing: AppSizes.spaceXs,
                  children: <Widget>[
                    NeoButton(
                      compact: true,
                      color: AppColors.surfaceWarm,
                      shadowOffset: AppSizes.shadowSmallOffset,
                      icon: Icons.zoom_out_rounded,
                      label: 'Perkecil',
                      onPressed: canOut && !_saving
                          ? () => _controller.zoomBy(0.8, side)
                          : null,
                    ),
                    NeoButton(
                      compact: true,
                      color: AppColors.surfaceWarm,
                      shadowOffset: AppSizes.shadowSmallOffset,
                      icon: Icons.zoom_in_rounded,
                      label: 'Perbesar',
                      onPressed: canIn && !_saving
                          ? () => _controller.zoomBy(1.25, side)
                          : null,
                    ),
                    NeoButton(
                      compact: true,
                      color: AppColors.surfaceWarm,
                      shadowOffset: AppSizes.shadowSmallOffset,
                      label: 'Pusatkan',
                      onPressed:
                          _saving ? null : () => _controller.centerOnFrame(side),
                    ),
                    NeoButton(
                      compact: true,
                      color: AppColors.surface,
                      shadowOffset: AppSizes.shadowSmallOffset,
                      label: 'Reset',
                      onPressed:
                          _saving ? null : () => _controller.fitToFrame(side),
                    ),
                  ],
                ),
                SizedBox(height: compact ? AppSizes.spaceSm : AppSizes.spaceMd),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: NeoButton(
                        expand: true,
                        compact: compact,
                        color: AppColors.surface,
                        label: 'Batal',
                        onPressed: _saving
                            ? null
                            : () => Navigator.of(context).pop<Uint8List>(null),
                      ),
                    ),
                    const SizedBox(width: AppSizes.spaceMd),
                    Expanded(
                      child: NeoButton(
                        expand: true,
                        compact: compact,
                        color: AppColors.accentYellow,
                        icon: _saving ? null : Icons.check_rounded,
                        label: _saving ? 'Menyimpan...' : 'Simpan',
                        onPressed: _saving ? null : () => _confirmCrop(side),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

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
    canvas.drawLine(frame.topLeft, frame.topLeft + const Offset(cLen, 0), _cornerPaint);
    canvas.drawLine(frame.topLeft, frame.topLeft + const Offset(0, cLen), _cornerPaint);
    canvas.drawLine(frame.topRight, frame.topRight - const Offset(cLen, 0), _cornerPaint);
    canvas.drawLine(frame.topRight, frame.topRight + const Offset(0, cLen), _cornerPaint);
    canvas.drawLine(frame.bottomLeft, frame.bottomLeft + const Offset(cLen, 0), _cornerPaint);
    canvas.drawLine(frame.bottomLeft, frame.bottomLeft - const Offset(0, cLen), _cornerPaint);
    canvas.drawLine(frame.bottomRight, frame.bottomRight - const Offset(cLen, 0), _cornerPaint);
    canvas.drawLine(frame.bottomRight, frame.bottomRight - const Offset(0, cLen), _cornerPaint);
  }

  @override
  bool shouldRepaint(covariant _CropMask old) => old.frame != frame;
}
