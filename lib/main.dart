import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'controllers/app_controller.dart';
import 'core/app_colors.dart';
import 'core/app_constants.dart';
import 'core/app_motion.dart';
import 'core/app_sizes.dart';
import 'core/app_theme.dart';
import 'views/pages/onboarding_page.dart';
import 'views/pages/root_shell.dart';
import 'views/widgets/entry_splash_gate.dart';
import 'views/widgets/neo_sheet_motion.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id');
  final AppController controller = AppController();
  await controller.init();
  runApp(
    ChangeNotifierProvider<AppController>.value(
      value: controller,
      child: const RemedyMathApp(),
    ),
  );
}

class RemedyMathApp extends StatefulWidget {
  const RemedyMathApp({super.key});

  @override
  State<RemedyMathApp> createState() => _RemedyMathAppState();
}

class _RemedyMathAppState extends State<RemedyMathApp> {
  bool? _initialHasProfile;
  bool? _lastHasProfile;
  bool _playAuthEntrySplash = false;
  bool _playDashEntrySplash = false;

  @override
  Widget build(BuildContext context) {
    final bool hasProfile =
        context.select<AppController, bool>((c) => c.profile != null);

    if (_initialHasProfile == null) {
      _initialHasProfile = hasProfile;
      _playAuthEntrySplash = !hasProfile;
      _playDashEntrySplash = hasProfile;
    } else if (_lastHasProfile != null && _lastHasProfile != hasProfile) {
      // Hanya putar splash pada cold launch awal; perpindahan profil/logout
      // selanjutnya memakai transisi _RootSwitcher Neo-Brutal Sheet Rise.
      _playAuthEntrySplash = false;
      _playDashEntrySplash = false;
    }
    _lastHasProfile = hasProfile;

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      // Light-only. Aksen neobrutalism sangat jenuh sementara tinta
      // hampir hitam, jadi pada latar gelap bayangan tajam hilang dan
      // kartu kehilangan bentuknya. Lihat PLANNING.md §6.
      themeMode: ThemeMode.light,
      home: _RootSwitcher(
        hasProfile: hasProfile,
        playAuthEntrySplash: _playAuthEntrySplash,
        playDashEntrySplash: _playDashEntrySplash,
        onAuthEntryCompleted: () => _playAuthEntrySplash = false,
        onDashEntryCompleted: () => _playDashEntrySplash = false,
      ),
    );
  }
}

class _RootSwitcher extends StatelessWidget {
  const _RootSwitcher({
    required this.hasProfile,
    required this.playAuthEntrySplash,
    required this.playDashEntrySplash,
    required this.onAuthEntryCompleted,
    required this.onDashEntryCompleted,
  });

  final bool hasProfile;
  final bool playAuthEntrySplash;
  final bool playDashEntrySplash;
  final VoidCallback onAuthEntryCompleted;
  final VoidCallback onDashEntryCompleted;

  @override
  Widget build(BuildContext context) {
    final Widget screen = hasProfile
        ? EntryDashSplashGate(
            key: const ValueKey<bool>(true),
            playSplash: playDashEntrySplash,
            onCompleted: onDashEntryCompleted,
            child: const RootShell(),
          )
        : OnboardingPage(
            key: const ValueKey<bool>(false),
            playEntrySplash: playAuthEntrySplash,
            onEntryCompleted: onAuthEntryCompleted,
          );

    final Duration duration = AppMotion.of(context, AppMotion.rootSwitch);

    return AnimatedSwitcher(
      key: const ValueKey<String>('root_switcher'),
      duration: duration,
      reverseDuration: duration,
      switchInCurve: Curves.linear,
      switchOutCurve: Curves.linear,
      layoutBuilder: (Widget? currentChild, List<Widget> previousChildren) {
        return ColoredBox(
          color: AppColors.background,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              ...previousChildren,
              if (currentChild != null) currentChild,
            ],
          ),
        );
      },
      transitionBuilder: (Widget child, Animation<double> animation) {
        if (duration == Duration.zero) return child;
        final bool isIncoming = child.key == ValueKey<bool>(hasProfile);
        return _NeoRootTransitionLayer(
          isIncoming: isIncoming,
          animation: animation,
          child: child,
        );
      },
      child: screen,
    );
  }
}

/// Layer transisi seragam untuk [_RootSwitcher] dengan struktur widget identik
/// antara layar masuk & keluar agar `State` layar sebelumnya (mis. Form Daftar
/// di [OnboardingPage]) tidak pernah di-reset ke layar awal saat keluar.
class _NeoRootTransitionLayer extends StatelessWidget {
  const _NeoRootTransitionLayer({
    required this.isIncoming,
    required this.animation,
    required this.child,
  });

  final bool isIncoming;
  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      child: RepaintBoundary(child: child),
      builder: (_, Widget? pageChild) {
        final double raw = animation.value.clamp(0.0, 1.0);
        final bool settled = isIncoming && raw >= 0.999;
        final double inT = AppMotion.easePageFlow.transform(raw);
        final double exitT =
            AppMotion.easePageFlow.transform((1.0 - raw).clamp(0.0, 1.0));
        final double settleT = Curves.easeOut.transform(
          ((raw - 0.80) / 0.20).clamp(0.0, 1.0),
        );

        final double dy = isIncoming ? (1.0 - inT) : (-0.04 * exitT);
        final double scale = isIncoming ? 1.0 : (1.0 - 0.03 * exitT);
        final double topRadius = (!isIncoming || settled)
            ? 0.0
            : AppSizes.radiusSheet * (1.0 - settleT);
        final double borderWidth = (!isIncoming || settled)
            ? 0.0
            : AppSizes.borderSheet * (1.0 - settleT);
        final double scrimAlpha =
            isIncoming ? 0.0 : (0.12 * exitT).clamp(0.0, 1.0);

        return Stack(
          fit: StackFit.expand,
          children: <Widget>[
            FractionalTranslation(
              translation: Offset(0.0, dy),
              child: Transform.scale(
                scale: scale,
                child: NeoSheetSurface(
                  topRadius: topRadius,
                  borderWidth: borderWidth,
                  child: pageChild!,
                ),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: ColoredBox(
                  color: AppColors.ink.withValues(alpha: scrimAlpha),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
