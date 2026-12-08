import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../widgets/figma_scaffold.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/settings/presentation/pages/privacy_policy_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../../features/splash/presentation/pages/welcome_page.dart';
import '../../features/katha/domain/entities/story.dart';
import '../../features/katha/presentation/pages/katha_home_page.dart';
import '../../features/katha/presentation/pages/katha_explore_page.dart';
import '../../features/katha/presentation/pages/katha_universe_detail_page.dart';
import '../../features/katha/presentation/pages/katha_story_cover_page.dart';
import '../../features/katha/presentation/pages/katha_reader_page.dart';
import '../../features/katha/presentation/pages/katha_sources_page.dart';
import '../../features/katha/presentation/pages/katha_bookmarks_page.dart';
import '../../features/katha/presentation/pages/katha_report_page.dart';
import '../../features/katha/presentation/pages/katha_search_page.dart';

class AppRoutes {
  const AppRoutes._();

  static const String splash = '/splash';
  static const String welcome = '/welcome';
  static const String home = '/';
  static const String deities = '/deities';
  static const String library = '/library';
  static const String niyam = '/niyam';
  static const String search = '/search';
  static const String settings = '/settings';
  static const String reader = '/reader';
  static const String privacy = '/privacy';

  // KATHA Embedded Storytelling Routes
  static const String katha = '/katha';
  static const String kathaExplore = '/katha/explore';
  static const String kathaUniverse = '/katha/universe/:universeId';
  static const String kathaStory = '/katha/story/:storyId';
  static const String kathaRead = '/katha/story/:storyId/read';
  static const String kathaReadDirect = '/katha/read/:storyId';
  static const String kathaReader = '/katha/reader/:storyId';
  static const String kathaSources = '/katha/story/:storyId/sources';
  static const String kathaBookmarks = '/katha/bookmarks';
  static const String kathaReport = '/katha/report';
  static const String kathaSearch = '/katha/search';
  static const String kathaRetelling = '/katha/how-we-retell';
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
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.welcome,
      name: 'welcome',
      builder: (context, state) => const WelcomePage(),
    ),

    // ShellRoute wraps primary 5-tab Story World pages with FigmaScaffold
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
            child: KathaHomePage(showAppBar: false),
          ),
        ),
        GoRoute(
          path: AppRoutes.kathaExplore,
          name: 'katha_explore',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: KathaExplorePage(showAppBar: false),
          ),
        ),
        GoRoute(
          path: AppRoutes.kathaSearch,
          name: 'katha_search',
          pageBuilder: (context, state) {
            final query = state.uri.queryParameters['q'];
            return NoTransitionPage(
              child: KathaSearchPage(
                key: ValueKey(query),
                showAppBar: false,
                initialQuery: query,
              ),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.kathaBookmarks,
          name: 'katha_bookmarks',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: KathaBookmarksPage(showAppBar: false),
          ),
        ),
        GoRoute(
          path: AppRoutes.settings,
          name: 'settings',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: SettingsPage(),
          ),
        ),
      ],
    ),

    // Deep Link routes: /r/:workSlug/:stanzaIndex and /r/:workSlug -> KATHA Story Reader
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: '/r/:workSlug/:stanzaIndex',
      builder: (context, state) {
        final workSlug = state.pathParameters['workSlug'] ?? 'story-ram-balakanda';
        return KathaReaderPage(storyId: workSlug);
      },
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: '/r/:workSlug',
      builder: (context, state) {
        final workSlug = state.pathParameters['workSlug'] ?? 'story-ram-balakanda';
        return KathaReaderPage(storyId: workSlug);
      },
    ),

    // Full-screen Privacy Policy & Play Store compliance view
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.privacy,
      name: 'privacy',
      builder: (context, state) => const PrivacyPolicyPage(),
    ),

    // KATHA Embedded Storytelling Routes
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.katha,
      name: 'katha',
      builder: (context, state) => const KathaHomePage(),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.kathaUniverse,
      name: 'katha_universe',
      builder: (context, state) {
        final universeId = state.pathParameters['universeId'] ?? 'u-ramayana';
        return KathaUniverseDetailPage(universeId: universeId);
      },
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.kathaStory,
      name: 'katha_story',
      builder: (context, state) {
        final storyId = state.pathParameters['storyId'] ?? 'story-ram-balakanda';
        final story = state.extra as KathaStory?;
        return KathaStoryCoverPage(storyId: storyId, initialStory: story);
      },
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.kathaRead,
      name: 'katha_read',
      builder: (context, state) {
        final storyId = state.pathParameters['storyId'] ?? 'story-ram-balakanda';
        return KathaReaderPage(
          storyId: storyId,
          listen: state.uri.queryParameters['listen'] == '1',
          segmentId: state.uri.queryParameters['segment'],
        );
      },
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.kathaReadDirect,
      name: 'katha_read_direct',
      builder: (context, state) {
        final storyId = state.pathParameters['storyId'] ?? 'story-ram-balakanda';
        return KathaReaderPage(storyId: storyId);
      },
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.kathaReader,
      name: 'katha_reader',
      builder: (context, state) {
        final storyId = state.pathParameters['storyId'] ?? 'story-ram-balakanda';
        return KathaReaderPage(storyId: storyId);
      },
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.kathaSources,
      name: 'katha_sources',
      builder: (context, state) {
        final storyId = state.pathParameters['storyId'] ?? 'story-ram-balakanda';
        return KathaSourcesPage(storyId: storyId);
      },
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.kathaRetelling,
      name: 'katha_retelling',
      builder: (context, state) => const KathaSourcesPage(),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.kathaReport,
      name: 'katha_report',
      builder: (context, state) {
        final storyId = state.uri.queryParameters['storyId'];
        final segmentId = state.uri.queryParameters['segmentId'];
        return KathaReportPage(storyId: storyId, segmentId: segmentId);
      },
    ),
  ],
);

