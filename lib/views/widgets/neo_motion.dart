import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/app_motion.dart';
import '../../core/app_sizes.dart';

/// Animasi masuk non-blocking dengan stagger berbasis [Interval] memakai
/// `FadeTransition` + `SlideTransition` GPU-composited (nol `Opacity` saveLayer).
class NeoReveal extends StatefulWidget {
  const NeoReveal({
    super.key,
    required this.child,
    this.index = 0,
    this.slideY = 16,
  });

  final Widget child;
  final int index;
  final double slideY;

  @override
  State<NeoReveal> createState() => _NeoRevealState();
}

class _NeoRevealState extends State<NeoReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late CurvedAnimation _curve;
  late Animation<Offset> _slideAnim;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    final int clampedIndex = widget.index.clamp(0, 3);
    final int delayMs = AppMotion.staggerStep.inMilliseconds * clampedIndex;
    final int totalMs = AppMotion.reveal.inMilliseconds + delayMs;
    final double startFraction = totalMs == 0 ? 0.0 : delayMs / totalMs;
    _ctrl = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: totalMs),
    );
    _curve = CurvedAnimation(
      parent: _ctrl,
      curve: Interval(startFraction, 1.0, curve: AppMotion.easePageFlow),
    );
    _slideAnim = _curve.drive(
      Tween<Offset>(
        begin: Offset(0.0, widget.slideY / 400.0),
        end: Offset.zero,
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool reduced = AppMotion.isReduced(context);
    if (reduced) {
      _ctrl.value = 1.0;
      _started = true;
      return;
    }
    if (!_started) {
      _started = true;
      _ctrl.forward();
    }
  }

  @override
  void dispose() {
    _curve.dispose();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (AppMotion.isReduced(context)) return widget.child;
    return FadeTransition(
      opacity: _curve,
      child: SlideTransition(
        position: _slideAnim,
        child: RepaintBoundary(child: widget.child),
      ),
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
    )..addStatusListener((AnimationStatus status) {
        if (status == AnimationStatus.completed && _outgoing != null) {
          _outgoing = null;
        }
      });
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
      final double prevT = AppMotion.easePageFlow.transform(_ctrl.value);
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

    return AnimatedBuilder(
      animation: _ctrl,
      child: RepaintBoundary(child: widget.child),
      builder: (_, Widget? incomingChild) {
        final double raw = _ctrl.value;
        final bool settled = reduced || raw >= 0.999;
        final double t = settled ? 1.0 : AppMotion.easePageFlow.transform(raw);
        final double inX = settled ? 0.0 : _incomingStartX * (1.0 - t);
        final Widget? outWidget = settled ? null : _outgoing;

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
                    child: RepaintBoundary(child: outWidget),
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

/// Bingkai fokus Neo-Brutalist: mengangkat input dengan bayangan tajam 2dp
/// saat [focusNode] aktif tanpa mengubah tata letak.
class NeoFocusFrame extends StatefulWidget {
  const NeoFocusFrame({
    super.key,
    required this.focusNode,
    required this.child,
    this.radius = AppSizes.radiusCard,
  });

  final FocusNode focusNode;
  final Widget child;
  final double radius;

  @override
  State<NeoFocusFrame> createState() => _NeoFocusFrameState();
}

class _NeoFocusFrameState extends State<NeoFocusFrame> {
  late bool _focused;

  @override
  void initState() {
    super.initState();
    _focused = widget.focusNode.hasFocus;
    widget.focusNode.addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(covariant NeoFocusFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode.removeListener(_onFocusChanged);
      _focused = widget.focusNode.hasFocus;
      widget.focusNode.addListener(_onFocusChanged);
    }
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocusChanged);
    super.dispose();
  }

  void _onFocusChanged() {
    final bool next = widget.focusNode.hasFocus;
    if (next != _focused && mounted) {
      setState(() => _focused = next);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool reduced = AppMotion.isReduced(context);
    final Duration duration = AppMotion.of(context, AppMotion.focusLift);
    return AnimatedContainer(
      duration: duration,
      curve: AppMotion.easeOut,
      padding: const EdgeInsets.all(3),
      transform: (!_focused || reduced)
          ? Matrix4.identity()
          : Matrix4.translationValues(0.0, -1.5, 0.0),
      decoration: BoxDecoration(
        color: _focused ? AppColors.accentYellow : Colors.transparent,
        borderRadius: AppSizes.radius(widget.radius + 3),
        border: Border.all(
          color: _focused ? AppColors.ink : Colors.transparent,
          width: AppSizes.borderThin,
        ),
      ),
      child: widget.child,
    );
  }
}

/// Getar horizontal teredam satu kali jalan saat validasi form gagal.
class NeoShake extends StatefulWidget {
  const NeoShake({
    super.key,
    required this.trigger,
    required this.child,
    this.distance = 8.0,
  });

  final int trigger;
  final Widget child;
  final double distance;

  @override
  State<NeoShake> createState() => _NeoShakeState();
}

class _NeoShakeState extends State<NeoShake>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: AppMotion.errorShake,
    );
  }

  @override
  void didUpdateWidget(covariant NeoShake oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger != oldWidget.trigger &&
        widget.trigger > 0 &&
        !AppMotion.isReduced(context)) {
      _ctrl.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      child: widget.child,
      builder: (BuildContext ctx, Widget? child) {
        final double t = _ctrl.value;
        final bool active = !AppMotion.isReduced(ctx) && t > 0.0 && t < 1.0;
        final double dx = active
            ? math.sin(t * math.pi * 5.0) * math.pow(1.0 - t, 1.35) * widget.distance
            : 0.0;
        return Transform.translate(
          offset: Offset(dx, 0.0),
          child: child,
        );
      },
    );
  }
}
