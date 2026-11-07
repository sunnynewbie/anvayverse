import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/figma_scaffold.dart';
import '../../features/deities/presentation/pages/deity_explorer_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/library/presentation/pages/library_page.dart';
import '../../features/nitya_niyam/presentation/pages/nitya_niyam_page.dart';
import '../../features/reader/presentation/pages/sacred_pooja_reader_page.dart';
import '../../features/search/presentation/pages/search_page.dart';
import '../../features/settings/presentation/pages/language_settings_page.dart';
import '../../features/settings/presentation/pages/privacy_policy_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';

class AppRoutes {
  const AppRoutes._();

  static const String splash = '/splash';
  static const String home = '/';
  static const String deities = '/deities';
  static const String library = '/library';
  static const String niyam = '/niyam';
  static const String search = '/search';
  static const String settings = '/settings';
  static const String reader = '/reader';
  static const String privacy = '/privacy';
}

final GlobalKey<NavigatorState> rootNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'root');
final GlobalKey<NavigatorState> shellNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'shell');

final GoRouter appRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: AppRoutes.splash,
  debugLogDiagnostics: false,
  routes: [
    // Initial splash page before entering bottom tab shell
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.splash,
      name: 'splash',
      builder: (context, state) => const SplashPage(),
    ),

    // ShellRoute wraps primary bottom-tab pages with FigmaScaffold
    ShellRoute(
      navigatorKey: shellNavigatorKey,
      builder: (context, state, child) {
        return FigmaScaffold(body: child);
      },
      routes: [
        GoRoute(
          path: AppRoutes.home,
          name: 'home',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: HomePage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.deities,
          name: 'deities',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: DeityExplorerPage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.library,
          name: 'library',
          pageBuilder: (context, state) {
            final category = state.uri.queryParameters['category'];
            final deity = state.uri.queryParameters['deity'];
            return NoTransitionPage(
              child: LibraryPage(
                initialCategory: category,
                initialDeityId: deity,
              ),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.niyam,
          name: 'niyam',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: NityaNiyamPage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.search,
          name: 'search',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: SearchPage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.settings,
          name: 'settings',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: LanguageSettingsPage(),
          ),
        ),
      ],
    ),

    // Full-screen sacred reader overlaid above the bottom nav tray & mini player
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.reader,
      name: 'reader',
      builder: (context, state) => const SacredPoojaReaderPage(),
    ),

    // Full-screen Privacy Policy & Play Store compliance view
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.privacy,
      name: 'privacy',
      builder: (context, state) => const PrivacyPolicyPage(),
    ),
  ],
);

