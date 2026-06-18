import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/series/presentation/screens/home_screen.dart';
import '../../features/source/presentation/screens/add_source_screen.dart';
import '../../shared/widgets/glass_nav_shell.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

GoRouter createRouter() {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    routes: [
      ShellRoute(
        builder: (context, state, child) => GlassNavShell(child: child),
        routes: [
          GoRoute(
            path: '/',
            name: 'home',
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const HomeScreen(),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/add-source',
        name: 'addSource',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const AddSourceScreen(),
        ),
      ),
    ],
  );
}
