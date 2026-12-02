import 'package:flutter/material.dart';

import '../../core/app_motion.dart';

/// Animasi masuk non-blocking dengan stagger berbasis [Interval] (tanpa Timer).
class NeoReveal extends StatelessWidget {
  const NeoReveal({
    super.key,
    required this.child,
    this.index = 0,
    this.slideY = 12,
  });

  final Widget child;
  final int index;
  final double slideY;

  @override
  Widget build(BuildContext context) {
    if (AppMotion.isReduced(context)) return child;

    final int clampedIndex = index.clamp(0, 6);
    final int delayMs = AppMotion.staggerStep.inMilliseconds * clampedIndex;
    final int totalMs = AppMotion.reveal.inMilliseconds + delayMs;
    final double startFraction = totalMs == 0 ? 0.0 : delayMs / totalMs;
    final Curve curve = Interval(
      startFraction,
      1.0,
      curve: AppMotion.easeOut,
    );

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: totalMs),
      curve: curve,
      child: child,
      builder: (_, double t, Widget? builtChild) {
        if (t >= 0.999) return builtChild!;
        final double opacity = t.clamp(0.0, 1.0);
        final double dy = slideY * (1.0 - t);
        final double scale = 0.97 + 0.03 * t;
        return Opacity(
          opacity: opacity,
          child: Transform.translate(
            offset: Offset(0, dy),
            child: Transform.scale(
              scale: scale,
              alignment: Alignment.center,
              child: builtChild,
            ),
          ),
        );
      },
    );
  }
}

/// Animasi count-up angka stat / theta dengan durasi & kurva standar.
class NeoCountUp extends StatelessWidget {
  const NeoCountUp({
    super.key,
    required this.value,
    required this.builder,
    this.begin = 0.0,
  });

  final double value;
  final double begin;
  final Widget Function(BuildContext context, double animatedValue) builder;

  @override
  Widget build(BuildContext context) {
    final Duration duration = AppMotion.of(context, AppMotion.progressFill);
    if (duration == Duration.zero) {
      return builder(context, value);
    }
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: begin, end: value),
      duration: duration,
      curve: AppMotion.easeOut,
      builder: (BuildContext ctx, double val, _) => builder(ctx, val),
    );
  }
}

/// Transisi antar-konten terarah (*directional fractional slide + fade*) yang
/// 100% *interruptible*: menangkap offset & opasitas berjalan saat diganti
/// cepat sehingga konten keluar tidak pernah melompat ke sisi berlawanan.
class NeoDirectionalSwap extends StatefulWidget {
  const NeoDirectionalSwap({
    super.key,
    required this.itemKey,
    required this.direction,
    required this.duration,
    required this.child,
    this.slideFraction = 0.06,
  });

  final Object itemKey;
  final int direction;
  final Duration duration;
  final Widget child;
  final double slideFraction;

  @override
  State<NeoDirectionalSwap> createState() => _NeoDirectionalSwapState();
}

class _NeoDirectionalSwapState extends State<NeoDirectionalSwap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  Widget? _outgoing;
  double _outgoingStartX = 0.0;
  double _outgoingEndX = 0.0;
  double _outgoingStartOpacity = 0.0;
  double _incomingStartX = 0.0;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      value: 1.0,
      duration: widget.duration,
    );
  }

  @override
  void didUpdateWidget(covariant NeoDirectionalSwap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.itemKey != widget.itemKey) {
      if (widget.duration == Duration.zero || AppMotion.isReduced(context)) {
        _outgoing = null;
        _ctrl.value = 1.0;
        return;
      }
      final double prevT = AppMotion.easeOut.transform(_ctrl.value);
      final int dir = widget.direction >= 0 ? 1 : -1;
      _outgoing = oldWidget.child;
      _outgoingStartX = _incomingStartX * (1.0 - prevT);
      _outgoingEndX = -widget.slideFraction * dir;
      _outgoingStartOpacity = prevT;
      _incomingStartX = widget.slideFraction * dir;
      _ctrl
        ..duration = widget.duration
        ..value = 0.0
        ..forward();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool reduced =
        widget.duration == Duration.zero || AppMotion.isReduced(context);
    if (reduced) {
      return widget.child;
    }

    return AnimatedBuilder(
      animation: _ctrl,
      child: widget.child,
      builder: (_, Widget? incomingChild) {
        final double raw = _ctrl.value;
        if (raw >= 0.999) {
          return incomingChild!;
        }
        final double t = AppMotion.easeOut.transform(raw);
        final double inX = _incomingStartX * (1.0 - t);
        final Widget? outWidget = _outgoing;

        return Stack(
          alignment: Alignment.topCenter,
          clipBehavior: Clip.none,
          children: <Widget>[
            if (outWidget != null && t < 1.0)
              IgnorePointer(
                child: FractionalTranslation(
                  translation: Offset(
                    _outgoingStartX + (_outgoingEndX - _outgoingStartX) * t,
                    0.0,
                  ),
                  child: Opacity(
                    opacity: (_outgoingStartOpacity * (1.0 - t)).clamp(0.0, 1.0),
                    child: outWidget,
                  ),
                ),
              ),
            FractionalTranslation(
              translation: Offset(inX, 0.0),
              child: Opacity(
                opacity: t.clamp(0.0, 1.0),
                child: incomingChild,
              ),
            ),
          ],
        );
      },
    );
  }
}
