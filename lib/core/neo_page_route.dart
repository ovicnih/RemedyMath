import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_motion.dart';
import 'app_sizes.dart';

/// Gaya transisi rute Neo-Brutalist (dipertahankan untuk kompatibilitas API
/// pemanggil; seluruh rute kini memakai gerak seragam *Neo-Brutal Sheet Rise*).
enum NeoRouteStyle { slideHorizontal, slideUp }

/// Transisi rute seragam RemedyMath bergaya **Neo-Brutal Sheet Rise**
/// (`380ms` maju / `300ms` kembali) memakai [AppMotion.easePageFlow]:
/// halaman masuk meluncur dari bawah sebagai sheet `#FFFDF5` dengan strip garis
/// tinta `3dp` di tepi atas yang memudar mulus saat mendarat, sementara halaman
/// sebelumnya bergeser halus ke atas (`dy -4%`, scrim tinta `12%`) tanpa
/// *full-screen ClipRRect* maupun `ScaleTransition` yang membebani GPU Android.
///
/// Otomatis nonaktif (`Duration.zero`) saat `MediaQuery.disableAnimationsOf` aktif.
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
          ) =>
              buildTransition(
            context,
            animation,
            secondaryAnimation,
            child,
            style: style,
          ),
        );

  final WidgetBuilder builder;
  final NeoRouteStyle style;

  static Widget buildTransition(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child, {
    NeoRouteStyle style = NeoRouteStyle.slideHorizontal,
  }) {
    if (AppMotion.isReduced(context)) return child;

    final Animation<double> easedIn = animation.drive(
      CurveTween(curve: AppMotion.easePageFlow),
    );
    final Animation<double> easedOut = secondaryAnimation.drive(
      CurveTween(curve: AppMotion.easePageFlow),
    );

    // Strip border atas 3dp aktif penuh sepanjang 0..0.82 lalu memudar ke 0.0
    // saat mendarat (1 quad GPU murni via FadeTransition, nol ClipRRect/CustomPaint).
    final Animation<double> edgeOpacity = animation.drive(
      TweenSequence<double>(<TweenSequenceItem<double>>[
        TweenSequenceItem<double>(
          tween: ConstantTween<double>(1.0),
          weight: 82,
        ),
        TweenSequenceItem<double>(
          tween: Tween<double>(begin: 1.0, end: 0.0)
              .chain(CurveTween(curve: Curves.easeOut)),
          weight: 18,
        ),
      ]),
    );

    final Widget incomingSheet = Stack(
      fit: StackFit.expand,
      children: <Widget>[
        ColoredBox(
          color: AppColors.background,
          child: RepaintBoundary(child: child),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: AppSizes.borderSheet,
          child: IgnorePointer(
            child: FadeTransition(
              opacity: edgeOpacity,
              child: const ColoredBox(color: AppColors.ink),
            ),
          ),
        ),
      ],
    );

    final Widget incoming = SlideTransition(
      position: easedIn.drive(
        Tween<Offset>(
          begin: const Offset(0.0, 1.0),
          end: Offset.zero,
        ),
      ),
      child: incomingSheet,
    );

    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        SlideTransition(
          position: easedOut.drive(
            Tween<Offset>(
              begin: Offset.zero,
              end: const Offset(0.0, -0.04),
            ),
          ),
          child: incoming,
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: FadeTransition(
              opacity: easedOut.drive(
                Tween<double>(begin: 0.0, end: 0.12),
              ),
              child: const ColoredBox(color: AppColors.ink),
            ),
          ),
        ),
      ],
    );
  }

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

/// Builder transisi tema global agar rute Material bawaan tetap seragam
/// dengan [NeoPageRoute].
class NeoPageTransitionsBuilder extends PageTransitionsBuilder {
  const NeoPageTransitionsBuilder({this.style = NeoRouteStyle.slideHorizontal});

  final NeoRouteStyle style;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) =>
      NeoPageRoute.buildTransition(
        context,
        animation,
        secondaryAnimation,
        child,
        style: style,
      );
}
