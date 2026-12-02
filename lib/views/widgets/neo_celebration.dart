import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/app_motion.dart';

/// Selebrasi partikel geometris Neo-Brutalist satu kali jalan (*one-shot*).
///
/// Seluruh `Paint` di-cache statis di luar `paint()`, dibungkus
/// [RepaintBoundary], dan otomatis menampilkan pose statis saat
/// [MediaQuery.disableAnimationsOf] aktif.
class NeoCelebrationBurst extends StatefulWidget {
  const NeoCelebrationBurst({
    super.key,
    required this.child,
    this.size = 112,
  });

  final Widget child;
  final double size;

  @override
  State<NeoCelebrationBurst> createState() => _NeoCelebrationBurstState();
}

class _NeoCelebrationBurstState extends State<NeoCelebrationBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fadeAnim;
  bool _started = false;
  bool _reduced = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: AppMotion.celebration,
    );
    _fadeAnim = TweenSequence<double>(<TweenSequenceItem<double>>[
      TweenSequenceItem<double>(
        tween: ConstantTween<double>(1.0),
        weight: 68,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 1.0, end: 0.0)
            .chain(CurveTween(curve: AppMotion.easeOut)),
        weight: 32,
      ),
    ]).animate(_ctrl);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = AppMotion.isReduced(context);
    if (!_started) {
      _started = true;
      if (_reduced) {
        _ctrl.value = 1.0;
      } else {
        _ctrl.forward();
      }
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: <Widget>[
          ExcludeSemantics(
            child: RepaintBoundary(
              child: SizedBox(
                width: widget.size,
                height: widget.size,
                child: _reduced
                    ? const CustomPaint(
                        painter: _NeoConfettiPainter(
                          progress: 1.0,
                          staticPose: true,
                        ),
                      )
                    : FadeTransition(
                        opacity: _fadeAnim,
                        child: AnimatedBuilder(
                          animation: _ctrl,
                          builder: (_, __) => CustomPaint(
                            painter: _NeoConfettiPainter(
                              progress: _ctrl.value,
                              staticPose: false,
                            ),
                          ),
                        ),
                      ),
              ),
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

enum _BurstShape { square, circle, triangle }

class _BurstParticle {
  const _BurstParticle({
    required this.angle,
    required this.distance,
    required this.size,
    required this.colorIndex,
    required this.shape,
    required this.spin,
  });

  final double angle;
  final double distance;
  final double size;
  final int colorIndex;
  final _BurstShape shape;
  final double spin;
}

class _NeoConfettiPainter extends CustomPainter {
  const _NeoConfettiPainter({
    required this.progress,
    required this.staticPose,
  });

  final double progress;
  final bool staticPose;

  static final List<Paint> _fillPaints = <Paint>[
    Paint()..color = AppColors.accentYellow,
    Paint()..color = AppColors.accentGreen,
    Paint()..color = AppColors.accentBlue,
    Paint()..color = AppColors.accentPink,
  ];

  static final Paint _strokePaint = Paint()
    ..color = AppColors.ink
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5;

  static final List<Path> _trianglePaths = List<Path>.generate(3, (int idx) {
    final double size = 6.0 + idx * 2.0;
    final double h = size * 0.6;
    return Path()
      ..moveTo(0, -h)
      ..lineTo(h * 0.88, h * 0.72)
      ..lineTo(-h * 0.88, h * 0.72)
      ..close();
  });

  static final List<_BurstParticle> _particles = List<_BurstParticle>.generate(
    18,
    (int i) {
      final double baseAngle = (i * math.pi * 2) / 18;
      final double angle = baseAngle + (i.isEven ? 0.1 : -0.08);
      final double distance = 0.72 + (i % 3) * 0.14;
      final double size = 6.0 + (i % 3) * 2.0;
      return _BurstParticle(
        angle: angle,
        distance: distance,
        size: size,
        colorIndex: i % _fillPaints.length,
        shape: _BurstShape.values[i % _BurstShape.values.length],
        spin: (i.isEven ? 1.0 : -1.0) * 1.4,
      );
    },
  );

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    // Jaga partikel + gravitasi + outline tetap di dalam batas widget.
    final double maxRadius = size.shortestSide * 0.36;

    if (staticPose) {
      for (int i = 0; i < _particles.length; i += 3) {
        final _BurstParticle p = _particles[i];
        final double r = maxRadius * 0.85;
        final Offset pos = Offset(
          center.dx + math.cos(p.angle) * r,
          center.dy + math.sin(p.angle) * r,
        );
        _drawShape(canvas, pos, i % 3, p.size, p.colorIndex, p.shape, 0.2);
      }
      return;
    }

    if (progress <= 0.0 || progress >= 0.999) return;
    final double travel = Curves.easeOutCubic.transform(progress);

    for (int i = 0; i < _particles.length; i++) {
      final _BurstParticle p = _particles[i];
      final double r = maxRadius * p.distance * travel;
      final double gravity = 8.0 * progress * progress;
      final Offset pos = Offset(
        center.dx + math.cos(p.angle) * r,
        center.dy + math.sin(p.angle) * r + gravity,
      );
      _drawShape(
        canvas,
        pos,
        i % 3,
        p.size,
        p.colorIndex,
        p.shape,
        p.spin * travel,
      );
    }
  }

  void _drawShape(
    Canvas canvas,
    Offset pos,
    int sizeBucket,
    double size,
    int colorIndex,
    _BurstShape shape,
    double rotation,
  ) {
    final Paint fill = _fillPaints[colorIndex];
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.rotate(rotation);
    switch (shape) {
      case _BurstShape.square:
        final Rect rect = Rect.fromCenter(
          center: Offset.zero,
          width: size,
          height: size,
        );
        canvas.drawRect(rect, fill);
        canvas.drawRect(rect, _strokePaint);
      case _BurstShape.circle:
        final double r = size * 0.5;
        canvas.drawCircle(Offset.zero, r, fill);
        canvas.drawCircle(Offset.zero, r, _strokePaint);
      case _BurstShape.triangle:
        final Path tri = _trianglePaths[sizeBucket];
        canvas.drawPath(tri, fill);
        canvas.drawPath(tri, _strokePaint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _NeoConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.staticPose != staticPose;
}
