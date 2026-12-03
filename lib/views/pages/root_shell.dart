import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:provider/provider.dart';

import '../../controllers/app_controller.dart';
import '../../core/app_colors.dart';
import '../../core/app_motion.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/neo_sheet_motion.dart';
import 'dashboard_page.dart';
import 'diagnostic_page.dart';
import 'progress_page.dart';
import 'remedial_tab_page.dart';

/// Kerangka utama aplikasi: empat tab dengan state terjaga dalam
/// [_DualLayerTabViewport] berbasis [SpringSimulation] + floating Neo dock.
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

    return Scaffold(
      backgroundColor: AppColors.background,
      body: _DualLayerTabViewport(
        tabIndex: tabIndex,
        pages: _pages,
      ),
      bottomNavigationBar: NeoEntryStaggerItem(
        index: 3,
        child: AppBottomNav(
          currentIndex: tabIndex,
          destinations: _destinations,
          onSelect: context.read<AppController>().setTab,
        ),
      ),
    );
  }
}

class _DualLayerTabViewport extends StatefulWidget {
  const _DualLayerTabViewport({
    required this.tabIndex,
    required this.pages,
  });

  final int tabIndex;
  final List<Widget> pages;

  @override
  State<_DualLayerTabViewport> createState() => _DualLayerTabViewportState();
}

class _DualLayerTabViewportState extends State<_DualLayerTabViewport>
    with SingleTickerProviderStateMixin {
  late final AnimationController _tabCtrl;
  int? _outgoingIndex;
  int _direction = 1;

  @override
  void initState() {
    super.initState();
    _tabCtrl = AnimationController.unbounded(
      vsync: this,
      value: 1.0,
    )..addStatusListener(_onTransitionStatus);
  }

  void _onTransitionStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      if (_tabCtrl.value != 1.0) {
        _tabCtrl.value = 1.0;
      }
      if (_outgoingIndex != null && mounted) {
        setState(() => _outgoingIndex = null);
      }
    }
  }

  @override
  void didUpdateWidget(covariant _DualLayerTabViewport oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tabIndex != widget.tabIndex) {
      _direction = widget.tabIndex > oldWidget.tabIndex ? 1 : -1;
      if (AppMotion.isReduced(context)) {
        _outgoingIndex = null;
        _tabCtrl.value = 1.0;
      } else {
        _outgoingIndex = oldWidget.tabIndex;
        _tabCtrl.value = 0.0;
        _tabCtrl.animateWith(
          SpringSimulation(
            AppMotion.spatialTab,
            0.0,
            1.0,
            0.0,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _tabCtrl
      ..removeStatusListener(_onTransitionStatus)
      ..dispose();
    super.dispose();
  }

  List<int> _orderedIndices(int count, int active, int? outgoing) {
    final List<int> order = <int>[];
    for (int i = 0; i < count; i++) {
      if (i != active && i != outgoing) {
        order.add(i);
      }
    }
    if (outgoing != null &&
        outgoing != active &&
        outgoing >= 0 &&
        outgoing < count) {
      order.add(outgoing);
    }
    if (active >= 0 && active < count) {
      order.add(active);
    }
    return order;
  }

  @override
  Widget build(BuildContext context) {
    final bool reduced = AppMotion.isReduced(context);
    final int count = widget.pages.length;
    final int active = widget.tabIndex.clamp(0, count - 1);
    final int? outgoing = reduced ? null : _outgoingIndex;
    final List<int> paintOrder = _orderedIndices(count, active, outgoing);

    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          for (final int i in paintOrder)
            _buildTabLayer(
              index: i,
              isActive: i == active,
              isOutgoing: outgoing != null && i == outgoing && i != active,
              isTransitioning: outgoing != null && !reduced,
            ),
        ],
      ),
    );
  }

  Widget _buildTabLayer({
    required int index,
    required bool isActive,
    required bool isOutgoing,
    required bool isTransitioning,
  }) {
    final bool visible = isActive || isOutgoing;
    final bool animateLayer = isTransitioning && visible;
    final Animation<double> listenable =
        animateLayer ? _tabCtrl : const AlwaysStoppedAnimation<double>(1.0);

    return KeyedSubtree(
      key: ValueKey<int>(index),
      child: Offstage(
        offstage: !visible,
        child: TickerMode(
          enabled: visible,
          child: HeroMode(
            enabled: isActive,
            child: IgnorePointer(
              ignoring: !isActive,
              child: ExcludeSemantics(
                excluding: !isActive,
                child: AnimatedBuilder(
                  animation: listenable,
                  child: RepaintBoundary(child: widget.pages[index]),
                  builder: (_, Widget? pageChild) {
                    if (!animateLayer) {
                      return FractionalTranslation(
                        translation: Offset.zero,
                        child: Transform.scale(
                          scale: 1.0,
                          child: Opacity(opacity: 1.0, child: pageChild),
                        ),
                      );
                    }

                    final double raw = _tabCtrl.value;
                    if (isOutgoing) {
                      final double clamped = raw.clamp(0.0, 1.0);
                      return FractionalTranslation(
                        translation:
                            Offset(-0.32 * _direction * clamped, 0.0),
                        child: Transform.scale(
                          scale: 1.0 - 0.03 * clamped,
                          child: Opacity(
                            opacity: (1.0 - 0.18 * clamped).clamp(0.0, 1.0),
                            child: pageChild,
                          ),
                        ),
                      );
                    }

                    return FractionalTranslation(
                      translation: Offset(_direction * (1.0 - raw), 0.0),
                      child: Transform.scale(
                        scale: 1.0,
                        child: Opacity(opacity: 1.0, child: pageChild),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
