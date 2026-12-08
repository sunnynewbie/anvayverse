import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../constants/app_colors.dart';
import '../constants/app_typography.dart';
import '../localization/app_localizations.dart';
import '../router/app_router.dart';
import '../../features/navigation/presentation/bloc/navigation_bloc.dart';
import '../../shared/widgets/accessible_icon_button.dart';
import '../../shared/widgets/paper/paper_bottom_nav.dart';

/// Reusable Master Scaffold matching Figma 1:1
class FigmaScaffold extends StatelessWidget {
  final Widget body;

  const FigmaScaffold({
    super.key,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NavigationBloc, NavigationState>(
      builder: (context, navState) {
        final currentPath = GoRouterState.of(context).uri.path;
        final currentTab = _currentTabFromPath(currentPath);
        final isHome = currentTab == AppTab.home;

        return PopScope(
          canPop: isHome,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            if (context.canPop()) {
              context.pop();
              return;
            }
            final navBloc = context.read<NavigationBloc>();
            final history = navBloc.state.tabHistory;
            if (history.length > 1) {
              navBloc.add(const PopTabEvent());
              final newHistory = List<AppTab>.from(history)..removeLast();
              final prevTab = newHistory.last;
              context.go(_routeForTab(prevTab));
            } else if (!isHome) {
              navBloc.add(const ChangeTabEvent(AppTab.home));
              context.go(AppRoutes.home);
            }
          },
          child: Scaffold(
            backgroundColor: AppColors.paper,
            body: SafeArea(
              bottom: false,
              child: Stack(
                children: [
                  Column(
                    children: [
                      // Redesigned tabs bring their own header.
                      if (!isHome && currentTab != AppTab.worlds && currentTab != AppTab.search) ...[
                        _buildTopAuspiciousBar(context),
                        _buildMainHeader(context),
                      ],
                      Expanded(child: body),
                    ],
                  ),

                // 5-Tab Story World Nav Tray
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: PaperBottomNav(
                    activeTab: _currentTabFromPath(GoRouterState.of(context).uri.path),
                    onTabSelected: (tab) {
                      context.read<NavigationBloc>().add(ChangeTabEvent(tab));
                      context.go(_routeForTab(tab));
                    },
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

  Widget _buildTopAuspiciousBar(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      color: AppColors.saffron,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              _getAuspiciousDayBarText(context),
              style: AppTypography.topAuspiciousBar,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.templeMaroon,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: Color(0xFF34D399),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  l10n.offlineReady,
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textOnAmber,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainHeader(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: AppColors.pearlSurface,
        border: Border(
          bottom: BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: InkWell(
              onTap: () {
                context.read<NavigationBloc>().add(const ChangeTabEvent(AppTab.home));
                context.go(AppRoutes.home);
              },
              borderRadius: BorderRadius.circular(8),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: AppColors.saffronLight,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.saffron.withValues(alpha: 0.2),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: const Text('📖', style: TextStyle(fontSize: 18)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                l10n.appName,
                                style: AppTypography.headerTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1.5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.saffronLight,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: AppColors.saffron.withValues(alpha: 0.2),
                                ),
                              ),
                              child: Text(
                                l10n.appNameSub,
                                style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.saffron,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          _getTimeGreeting(context),
                          style: AppTypography.headerSubtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AccessibleIconButton(
                icon: const Icon(Icons.search, size: 18, color: AppColors.textSecondary),
                semanticLabel: l10n.semanticsTabSearch,
                onTap: () {
                  context.read<NavigationBloc>().add(const ChangeTabEvent(AppTab.search));
                  context.go(AppRoutes.kathaSearch);
                },
              ),
              const SizedBox(width: 6),
              AccessibleIconButton(
                icon: const Icon(Icons.bookmarks_outlined, size: 18, color: AppColors.textSecondary),
                semanticLabel: l10n.semanticsTabSaved,
                onTap: () {
                  context.read<NavigationBloc>().add(const ChangeTabEvent(AppTab.bookmarks));
                  context.go(AppRoutes.kathaBookmarks);
                },
              ),
              const SizedBox(width: 6),
              AccessibleIconButton(
                icon: const Icon(Icons.settings_outlined, size: 18, color: AppColors.textSecondary),
                semanticLabel: l10n.semanticsTabSettings,
                onTap: () {
                  context.read<NavigationBloc>().add(const ChangeTabEvent(AppTab.settings));
                  context.go(AppRoutes.settings);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  AppTab _currentTabFromPath(String path) {
    if (path.startsWith(AppRoutes.kathaExplore)) return AppTab.worlds;
    if (path.startsWith(AppRoutes.kathaSearch)) return AppTab.search;
    if (path.startsWith(AppRoutes.kathaBookmarks)) return AppTab.bookmarks;
    if (path.startsWith(AppRoutes.settings)) return AppTab.settings;
    return AppTab.home;
  }

  String _routeForTab(AppTab tab) {
    switch (tab) {
      case AppTab.home:
        return AppRoutes.home;
      case AppTab.worlds:
        return AppRoutes.kathaExplore;
      case AppTab.search:
        return AppRoutes.kathaSearch;
      case AppTab.bookmarks:
        return AppRoutes.kathaBookmarks;
      case AppTab.settings:
        return AppRoutes.settings;
      case AppTab.deities:
      case AppTab.library:
      case AppTab.niyam:
        return AppRoutes.home;
    }
  }

  String _getAuspiciousDayBarText(BuildContext context) {
    final now = DateTime.now();
    final lang = Localizations.localeOf(context).languageCode;
    const days = <String, List<String>>{
      'en': ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'],
      'hi': ['सोमवार', 'मंगलवार', 'बुधवार', 'गुरुवार', 'शुक्रवार', 'शनिवार', 'रविवार'],
      'sa': ['सोमवार', 'मंगलवार', 'बुधवार', 'गुरुवार', 'शुक्रवार', 'शनिवार', 'रविवार'],
      'mr': ['सोमवार', 'मंगळवार', 'बुधवार', 'गुरुवार', 'शुक्रवार', 'शनिवार', 'रविवार'],
      'bn': ['সোমবার', 'মঙ্গলবার', 'বুধবার', 'বৃহস্পতিবার', 'শুক্রবার', 'শনিবার', 'রবিবার'],
      'ta': ['திங்கள்', 'செவ்வாய்', 'புதன்', 'வியாழன்', 'வெள்ளி', 'சனி', 'ஞாயிறு'],
      'te': ['సోమవారం', 'మంగళవారం', 'బుధవారం', 'గురువారం', 'శుక్రవారం', 'శనివారం', 'ఆదివారం'],
      'gu': ['સોમવાર', 'મંગળવાર', 'બુધવાર', 'ગુરુવાર', 'શુક્રવાર', 'શનિવાર', 'રવિવાર'],
    };
    final dayList = days[lang] ?? days['en']!;
    final dayName = dayList[now.weekday - 1];
    final l10n = AppLocalizations.of(context);
    return '✨ ${l10n.appName} • $dayName';
  }

  String _getTimeGreeting(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return '${l10n.appName} • ${l10n.kathaSubtitle}';
  }
}

