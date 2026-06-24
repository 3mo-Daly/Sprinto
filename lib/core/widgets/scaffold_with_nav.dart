import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sprinto/core/router/route_names.dart';
import 'package:sprinto/core/widgets/glass_bottom_nav.dart';

/// The shell that hosts the tabbed routes and the persistent floating nav.
///
/// Used by the [ShellRoute] so the nav stays put while only the body swaps. The
/// active tab is derived from the current location rather than held as state.
class ScaffoldWithNav extends StatelessWidget {
  const ScaffoldWithNav({required this.child, super.key});

  final Widget child;

  static const List<GlassNavItem> _items = <GlassNavItem>[
    GlassNavItem(icon: Icons.grid_view_rounded, label: 'Home'),
    GlassNavItem(icon: Icons.person_rounded, label: 'You'),
  ];

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final currentIndex = location.startsWith(RouteNames.profile) ? 1 : 0;

    return Scaffold(
      // Lets the body extend behind the floating nav.
      extendBody: true,
      body: Stack(
        children: <Widget>[
          Positioned.fill(child: child),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: Center(
                child: GlassBottomNav(
                  items: _items,
                  currentIndex: currentIndex,
                  onTap: (index) {
                    if (index == currentIndex) return;
                    context.go(
                      index == 0 ? RouteNames.home : RouteNames.profile,
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
