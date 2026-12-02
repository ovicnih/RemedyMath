import 'package:flutter/material.dart';

import 'app_motion.dart';

/// Gaya transisi layar Neo-Brutalist:
/// - [slideHorizontal]: geser kanan ringan 6% + fade untuk rute detail.
/// - [slideUp]: geser bawah ringan 6% + fade untuk alur modal (kuis / crop).
enum NeoRouteStyle { slideHorizontal, slideUp }

/// Transisi rute cepat (`<= 220ms`) yang menghormati `disableAnimations`.
class NeoPageRoute<T> extends PageRouteBuilder<T> {
  NeoPageRoute({
    required this.builder,
    this.style = NeoRouteStyle.slideHorizontal,
    super.settings,
    super.fullscreenDialog,
  }) : super(
          pageBuilder: (BuildContext context, _, __) => builder(context),
          transitionDuration: AppMotion.routeForward,
          reverseTransitionDuration: AppMotion.routeReverse,
          transitionsBuilder: (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
            Widget child,
          ) {
            if (AppMotion.isReduced(context)) return child;
            final Animation<double> eased = animation.drive(
              CurveTween(curve: AppMotion.easeOut),
            );
            final Offset begin = style == NeoRouteStyle.slideUp
                ? const Offset(0.0, 0.06)
                : const Offset(0.06, 0.0);
            return FadeTransition(
              opacity: eased,
              child: SlideTransition(
                position: eased.drive(
                  Tween<Offset>(begin: begin, end: Offset.zero),
                ),
                child: child,
              ),
            );
          },
        );

  final WidgetBuilder builder;
  final NeoRouteStyle style;

  @override
  Duration get transitionDuration {
    final BuildContext? ctx = navigator?.context;
    if (ctx != null && AppMotion.isReduced(ctx)) return Duration.zero;
    return super.transitionDuration;
  }

  @override
  Duration get reverseTransitionDuration {
    final BuildContext? ctx = navigator?.context;
    if (ctx != null && AppMotion.isReduced(ctx)) return Duration.zero;
    return super.reverseTransitionDuration;
  }
}
