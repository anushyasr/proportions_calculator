import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/tools/tool_registry.dart';
import 'features/gallery/component_gallery.dart';
import 'features/history/history_screen.dart';
import 'features/settings/privacy_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/shell/home_page.dart';
import 'features/shell/tool_page.dart';

/// `/` home, `/tool/:id`, `/history`, `/settings`, `/settings/privacy`, and (debug only) `/settings/gallery`.
///
/// Tool and settings are children of `/`, so the stack under them is always
/// home and back returns to it. Anything unknown goes home.
GoRouter createRouter({String initialLocation = '/'}) => GoRouter(
  initialLocation: initialLocation,
  onException: (context, state, router) => router.go('/'),
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomePage(),
      routes: [
        GoRoute(
          path: 'tool/:id',
          redirect: (context, state) =>
              toolById(state.pathParameters['id']) == null ? '/' : null,
          // One constant key: switching tools in list-detail updates this
          // page in place instead of animating a new one.
          pageBuilder: (context, state) => MaterialPage<void>(
            key: const ValueKey('tool-page'),
            child: ToolPage(toolId: state.pathParameters['id']!),
          ),
        ),
        GoRoute(
          path: 'history',
          builder: (context, state) => const HistoryScreen(),
        ),
        GoRoute(
          path: 'settings',
          builder: (context, state) => const SettingsScreen(),
          routes: [
            GoRoute(
              path: 'privacy',
              builder: (context, state) => const PrivacyScreen(),
            ),
            if (kDebugMode)
              GoRoute(
                path: 'gallery',
                builder: (context, state) => const ComponentGallery(),
              ),
          ],
        ),
      ],
    ),
  ],
);
