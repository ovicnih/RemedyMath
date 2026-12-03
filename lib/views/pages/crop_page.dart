import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../controllers/crop_controller.dart';
import '../../core/app_colors.dart';
import '../../core/app_motion.dart';
import '../../core/app_sizes.dart';
import '../../core/app_text_styles.dart';
import '../../services/profile_image_service.dart';
import '../widgets/common.dart';

part 'crop_painter.dart';

/// Layar crop foto profil 1:1 (menggunakan [CropController]) dengan kanvas
/// composite-only [Transform], listener terisolasi, & [RepaintBoundary] terpisah.
class CropPage extends StatefulWidget {
  const CropPage({super.key, required this.rawBytes});

  final List<int> rawBytes;

  @override
  State<CropPage> createState() => _CropPageState();
}

class _CropPageState extends State<CropPage>
    with SingleTickerProviderStateMixin {
  late final CropController _controller;
  late final AnimationController _snapCtrl;
  late final Listenable _canvasListenable;

  bool _saving = false;
  bool _animatingSnap = false;
  double? _activeSnapSide;
  double? _fromScale;
  double? _targetScale;
  Offset? _fromOffset;
  Offset? _targetOffset;

  @override
  void initState() {
    super.initState();
    _controller = CropController(rawBytes: widget.rawBytes);
    _snapCtrl = AnimationController(
      vsync: this,
      duration: AppMotion.cropSnap,
    )..addStatusListener((AnimationStatus status) {
        if (status == AnimationStatus.completed ||
            status == AnimationStatus.dismissed) {
          _animatingSnap = false;
          _activeSnapSide = null;
        }
      });
    _canvasListenable = Listenable.merge(<Listenable>[_controller, _snapCtrl]);
  }

  @override
  void dispose() {
    _snapCtrl.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _cancelSnap({double? syncSide}) {
    if (_animatingSnap && syncSide != null) {
      final double visualScale = _displayedScale(syncSide);
      final Offset visualOffset = _displayedOffset(syncSide);
      _snapCtrl.stop();
      _animatingSnap = false;
      _activeSnapSide = null;
      _controller.syncVisualPose(visualScale, visualOffset, syncSide);
      return;
    }
    if (_snapCtrl.isAnimating || _animatingSnap) {
      _snapCtrl.stop();
      _animatingSnap = false;
      _activeSnapSide = null;
    }
  }

  bool _isSnapValid(BuildContext context, double side) {
    if (!_animatingSnap || AppMotion.isReduced(context)) return false;
    if (_activeSnapSide == null || (side - _activeSnapSide!).abs() > 0.5) {
      return false;
    }
    return _fromScale != null &&
        _targetScale != null &&
        _fromOffset != null &&
        _targetOffset != null;
  }

  double _displayedScale(double side) {
    if (_animatingSnap &&
        _fromScale != null &&
        _targetScale != null &&
        _activeSnapSide != null &&
        (side - _activeSnapSide!).abs() <= 0.5) {
      final double t = AppMotion.easeSmooth.transform(_snapCtrl.value);
      return _fromScale! + (_targetScale! - _fromScale!) * t;
    }
    return _controller.scaleFor(side);
  }

  Offset _displayedOffset(double side) {
    if (_animatingSnap &&
        _fromOffset != null &&
        _targetOffset != null &&
        _activeSnapSide != null &&
        (side - _activeSnapSide!).abs() <= 0.5) {
      final double t = AppMotion.easeSmooth.transform(_snapCtrl.value);
      return Offset.lerp(_fromOffset!, _targetOffset!, t) ??
          _controller.offsetFor(side);
    }
    return _controller.offsetFor(side);
  }

  void _animateAction(double side, VoidCallback action) {
    final double startScale = _displayedScale(side);
    final Offset startOffset = _displayedOffset(side);
    action();
    if (AppMotion.isReduced(context)) {
      _cancelSnap();
      return;
    }
    _activeSnapSide = side;
    _fromScale = startScale;
    _fromOffset = startOffset;
    _targetScale = _controller.scaleFor(side);
    _targetOffset = _controller.offsetFor(side);
    _animatingSnap = true;
    _snapCtrl
      ..duration = AppMotion.cropSnap
      ..forward(from: 0.0);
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

    Widget body;
    if (_controller.error != null) {
      body = _ErrorPane(
        message: _controller.error!,
        onBack: () => Navigator.of(context).pop<Uint8List>(null),
      );
    } else if (_controller.dims == null) {
      body = const Center(
        child: CircularProgressIndicator(
          backgroundColor: AppColors.ink,
          color: AppColors.accentYellow,
        ),
      );
    } else {
      body = LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double maxW = constraints.maxWidth;
          final double maxH = constraints.maxHeight;
          final bool shortLandscape = maxW > maxH && maxH < 420;

          if (shortLandscape) {
            final double controlsW = (maxW * 0.42).clamp(210.0, 280.0);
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
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: remediAppBar(
        context,
        'Sesuaikan foto',
        showBack: true,
        disableProfileTap: true,
      ),
      body: SafeArea(child: body),
    );
  }

  Widget _buildCanvas(double side) {
    final ImageSize dims = _controller.dims!;
    final Rect frame = _controller.frameRect(side);
    final double rawW = dims.width.toDouble();
    final double rawH = dims.height.toDouble();

    return Container(
      width: double.infinity,
      height: double.infinity,
      color: AppColors.ink,
      alignment: Alignment.center,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onScaleStart: (ScaleStartDetails d) {
          _cancelSnap(syncSide: side);
          _controller.onScaleStart(d, side);
        },
        onScaleUpdate: (ScaleUpdateDetails d) {
          if (_animatingSnap) _cancelSnap(syncSide: side);
          _controller.onScaleUpdate(d, side);
        },
        onScaleEnd: (_) => _controller.onScaleEnd(),
        child: SizedBox(
          width: side,
          height: side,
          child: ClipRect(
            child: Stack(
              children: <Widget>[
                Positioned.fill(
                  child: RepaintBoundary(
                    child: AnimatedBuilder(
                      animation: _canvasListenable,
                      child: OverflowBox(
                        minWidth: rawW,
                        maxWidth: rawW,
                        minHeight: rawH,
                        maxHeight: rawH,
                        child: Image.memory(
                          _controller.imageBytes,
                          width: rawW,
                          height: rawH,
                          cacheWidth: dims.width > 2048 ? 2048 : null,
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
                      builder: (BuildContext ctx, Widget? imgChild) {
                        final bool useSnap = _isSnapValid(ctx, side);
                        final double s = useSnap
                            ? _displayedScale(side)
                            : _controller.scaleFor(side);
                        final Offset off = useSnap
                            ? _displayedOffset(side)
                            : _controller.offsetFor(side);
                        return Transform.translate(
                          offset: off,
                          child: Transform.scale(
                            scale: s,
                            alignment: Alignment.center,
                            child: imgChild,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                Positioned.fill(
                  child: RepaintBoundary(
                    child: IgnorePointer(
                      child: CustomPaint(
                        key: const ValueKey<String>('cropMask'),
                        size: Size.square(side),
                        painter: _CropMask(frame: frame),
                      ),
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
                ListenableBuilder(
                  listenable: _controller,
                  builder: (_, __) {
                    final bool canOut = _controller.canZoomOut(side);
                    final bool canIn = _controller.canZoomIn(side);
                    return Wrap(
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
                              ? () => _animateAction(
                                    side,
                                    () => _controller.zoomBy(0.8, side),
                                  )
                              : null,
                        ),
                        NeoButton(
                          compact: true,
                          color: AppColors.surfaceWarm,
                          shadowOffset: AppSizes.shadowSmallOffset,
                          icon: Icons.zoom_in_rounded,
                          label: 'Perbesar',
                          onPressed: canIn && !_saving
                              ? () => _animateAction(
                                    side,
                                    () => _controller.zoomBy(1.25, side),
                                  )
                              : null,
                        ),
                        NeoButton(
                          compact: true,
                          color: AppColors.surfaceWarm,
                          shadowOffset: AppSizes.shadowSmallOffset,
                          label: 'Pusatkan',
                          onPressed: _saving
                              ? null
                              : () => _animateAction(
                                    side,
                                    () => _controller.centerOnFrame(side),
                                  ),
                        ),
                        NeoButton(
                          compact: true,
                          color: AppColors.surface,
                          shadowOffset: AppSizes.shadowSmallOffset,
                          label: 'Reset',
                          onPressed: _saving
                              ? null
                              : () => _animateAction(
                                    side,
                                    () => _controller.fitToFrame(side),
                                  ),
                        ),
                      ],
                    );
                  },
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
