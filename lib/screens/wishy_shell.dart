import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/wishy_strings.dart';
import '../services/wishy_controller.dart';
import '../theme/wishy_theme.dart';
import '../widgets/sculpted_floating_dock.dart';
import '../widgets/tactile_fab.dart';
import '../widgets/wish_editor_sheet.dart';
import 'home_screen.dart';
import 'plan_screen.dart';
import 'wishes_screen.dart';
import 'you_mcp_screen.dart';

class WishyShell extends StatefulWidget {
  const WishyShell({super.key, required this.controller});
  final WishyController controller;

  @override
  State<WishyShell> createState() => _WishyShellState();
}

class _WishyShellState extends State<WishyShell> {
  int _currentIndex = 0;
  int _previousIndex = 0;

  void _selectTab(int next) {
    if (next == _currentIndex) return;
    setState(() {
      _previousIndex = _currentIndex;
      _currentIndex = next;
    });
  }

  Widget _buildPage(int index) {
    return switch (index) {
      0 => HomeScreen(
          key: const ValueKey('page_home'),
          controller: widget.controller,
          onOpenPlan: () => _selectTab(2),
          onOpenWishes: () => _selectTab(1),
          onOpenProfile: () => _selectTab(3),
        ),
      1 => WishesScreen(
          key: const ValueKey('page_wishes'),
          controller: widget.controller,
        ),
      2 => PlanScreen(
          key: const ValueKey('page_plan'),
          controller: widget.controller,
        ),
      _ => YouMcpScreen(
          key: const ValueKey('page_you'),
          controller: widget.controller,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final t = context.wishy;
    final s = context.l10n;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final movingForward = _currentIndex >= _previousIndex;
    final dirFactor = isRtl ? -1.0 : 1.0;
    final showFab = _currentIndex == 0 || _currentIndex == 1;

    final tabs = [
      WishyNavTab(
        label: s.navHome,
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
      ),
      WishyNavTab(
        label: s.navWishes,
        icon: Icons.favorite_outline_rounded,
        activeIcon: Icons.favorite_rounded,
      ),
      WishyNavTab(
        label: s.navPlan,
        icon: Icons.calendar_month_outlined,
        activeIcon: Icons.calendar_month_rounded,
      ),
      WishyNavTab(
        label: s.navYou,
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
      ),
    ];

    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final overlayStyle = SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: t.isDark ? Brightness.light : Brightness.dark,
          statusBarBrightness: t.isDark ? Brightness.dark : Brightness.light,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarIconBrightness:
              t.isDark ? Brightness.light : Brightness.dark,
        );

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: overlayStyle,
          child: Scaffold(
            backgroundColor: t.canvasBg,
            body: SafeArea(
              bottom: false,
              child: Stack(
                children: [
                  // Directional M3 Shared-Axis Fade-In / Fade-Out page transition (RTL-aware)
                  Positioned.fill(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, animation) {
                        final isIncoming =
                            child.key == ValueKey(_pageKey(_currentIndex));
                        final rawX = isIncoming
                            ? (movingForward ? 0.06 : -0.06)
                            : (movingForward ? -0.06 : 0.06);
                        final slide = Tween<Offset>(
                          begin: Offset(rawX * dirFactor, 0),
                          end: Offset.zero,
                        ).animate(animation);
                        final scale = Tween<double>(
                          begin: 0.975,
                          end: 1.0,
                        ).animate(animation);

                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: slide,
                            child: ScaleTransition(
                              scale: scale,
                              child: child,
                            ),
                          ),
                        );
                      },
                      child: _buildPage(_currentIndex),
                    ),
                  ),

                  // Soft bottom mist fading scrolled content gently behind detached dock
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 110,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            stops: const [0.35, 1.0],
                            colors: [
                              t.canvasBg,
                              t.canvasBg.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Truly floating tactile peach FAB — cleanly clear above the detached dock (RTL-aware)
                  PositionedDirectional(
                    end: 20,
                    bottom: MediaQuery.of(context).padding.bottom + 98,
                    child: TactileFab(
                      visible: showFab,
                      tooltip: s.addNewWishTooltip,
                      onPressed: () => showWishEditorSheet(
                        context,
                        controller: widget.controller,
                      ),
                    ),
                  ),

                  // Precision-flush detached sculpted floating pill dock
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: MediaQuery.of(context).padding.bottom,
                    child: SculptedFloatingDock(
                      tabs: tabs,
                      currentIndex: _currentIndex,
                      onSelect: _selectTab,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _pageKey(int index) => switch (index) {
        0 => 'page_home',
        1 => 'page_wishes',
        2 => 'page_plan',
        _ => 'page_you',
      };
}
