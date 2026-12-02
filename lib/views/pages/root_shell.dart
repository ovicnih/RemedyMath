import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/app_controller.dart';
import '../../core/app_colors.dart';
import '../../core/app_motion.dart';
import '../widgets/app_bottom_nav.dart';
import 'dashboard_page.dart';
import 'diagnostic_page.dart';
import 'progress_page.dart';
import 'remedial_tab_page.dart';

/// Kerangka utama aplikasi: empat tab dalam [IndexedStack] + floating Neo dock.
class RootShell extends StatelessWidget {
  const RootShell({super.key});

  static const List<AppBottomNavItem> _destinations = <AppBottomNavItem>[
    AppBottomNavItem(
      label: 'Beranda',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
    ),
    AppBottomNavItem(
      label: 'Diagnostik',
      icon: Icons.assignment_outlined,
      selectedIcon: Icons.assignment_rounded,
    ),
    AppBottomNavItem(
      label: 'Remedial',
      icon: Icons.menu_book_outlined,
      selectedIcon: Icons.menu_book_rounded,
    ),
    AppBottomNavItem(
      label: 'Progres',
      icon: Icons.insert_chart_outlined,
      selectedIcon: Icons.insert_chart_rounded,
    ),
  ];

  static const List<Widget> _pages = <Widget>[
    DashboardPage(),
    DiagnosticPage(),
    RemedialTabPage(),
    ProgressPage(),
  ];

  @override
  Widget build(BuildContext context) {
    final int tabIndex = context.select<AppController, int>(
      (AppController c) => c.tabIndex,
    );
    final Duration duration = AppMotion.of(context, AppMotion.tabSwitch);
    final bool reduced = AppMotion.isReduced(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: tabIndex,
        children: <Widget>[
          for (int i = 0; i < _pages.length; i++)
            // Matikan Hero subtree tab non-aktif (Hero lookup berhenti di outer HeroMode).
            HeroMode(
              enabled: i == tabIndex,
              child: AnimatedOpacity(
                opacity: i == tabIndex ? 1.0 : 0.0,
                duration: duration,
                curve: AppMotion.easeOut,
                child: AnimatedSlide(
                  offset: (i == tabIndex || reduced)
                      ? Offset.zero
                      : const Offset(0, 0.015),
                  duration: duration,
                  curve: AppMotion.easeOut,
                  child: _pages[i],
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: tabIndex,
        destinations: _destinations,
        onSelect: context.read<AppController>().setTab,
      ),
    );
  }
}
