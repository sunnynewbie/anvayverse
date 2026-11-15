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
      builder: (context, state) {
        final slug = state.uri.queryParameters['slug'];
        final stanza = state.uri.queryParameters['stanza'];
        return SacredPoojaReaderPage(
          initialWorkSlug: slug,
          initialStanzaIndex: stanza != null ? int.tryParse(stanza) : null,
        );
      },
    ),

    // Deep Link routes: /r/:workSlug/:stanzaIndex and /r/:workSlug
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: '/r/:workSlug/:stanzaIndex',
      builder: (context, state) {
        final workSlug = state.pathParameters['workSlug'];
        final stanzaIndex = state.pathParameters['stanzaIndex'];
        return SacredPoojaReaderPage(
          initialWorkSlug: workSlug,
          initialStanzaIndex: stanzaIndex != null ? int.tryParse(stanzaIndex) : null,
        );
      },
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: '/r/:workSlug',
      builder: (context, state) {
        final workSlug = state.pathParameters['workSlug'];
        final stanzaIndex = state.uri.queryParameters['stanza'];
        return SacredPoojaReaderPage(
          initialWorkSlug: workSlug,
          initialStanzaIndex: stanzaIndex != null ? int.tryParse(stanzaIndex) : null,
        );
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
      path: AppRoutes.kathaExplore,
      name: 'katha_explore',
      builder: (context, state) => const KathaExplorePage(),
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
        return KathaReaderPage(storyId: storyId);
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
      path: AppRoutes.kathaBookmarks,
      name: 'katha_bookmarks',
      builder: (context, state) => const KathaBookmarksPage(),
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
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.kathaSearch,
      name: 'katha_search',
      builder: (context, state) => const KathaSearchPage(),
    ),
  ],
);

