import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../constants/app_colors.dart';
import '../constants/app_typography.dart';
import '../localization/app_localizations.dart';
import '../router/app_router.dart';
import '../../features/navigation/presentation/bloc/navigation_bloc.dart';
import '../../features/reader/presentation/bloc/reader_bloc.dart';
import '../../shared/widgets/accessible_icon_button.dart';
import 'figma_bottom_nav_tray.dart';
import 'persistent_mini_player.dart';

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
            backgroundColor: AppColors.pearlSurface,
            body: SafeArea(
              bottom: false,
              child: Stack(
                children: [
                  Column(
                    children: [
                      _buildTopAuspiciousBar(context),
                      _buildMainHeader(context),
                      Expanded(child: body),
                    ],
                  ),

                // Floating Persistent Mini Player above Nav Tray
                BlocBuilder<ReaderBloc, ReaderState>(
                  builder: (context, readerState) {
                    final activeWork = readerState.activeWork;
                    if (activeWork == null) return const SizedBox.shrink();

                    return Positioned(
                      left: 0,
                      right: 0,
                      bottom: 64,
                      child: PersistentMiniPlayer(
                        titleGu: activeWork.title.forLocale(
                          Localizations.localeOf(context).languageCode,
                        ),
                        titleEng: activeWork.title.gujlish,
                        snippet: activeWork.stanzas.isNotEmpty
                            ? activeWork.stanzas.first.text.replaceAll('\n', ' ')
                            : 'જટાટવીગલજ્જલ પ્રવાહપાવિતસ્થલે...',
                        isPlaying: readerState.isAutoScrolling,
                        onTap: () {
                          context.push(AppRoutes.reader);
                        },
                        onTogglePlay: () {
                          context.read<ReaderBloc>().add(
                                const ToggleAutoScrollEvent(),
                              );
                        },
                        onClear: () {
                          context.read<ReaderBloc>().add(
                                const ClearActiveWorkEvent(),
                              );
                        },
                      ),
                    );
                  },
                ),

                // Exact 5-Tab Figma Nav Tray
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: FigmaBottomNavTray(
                    activeTab: _currentTabFromPath(GoRouterState.of(context).uri.path),
                    onTabSelected: (tab) {
                      context.read<NavigationBloc>().add(ChangeTabEvent(tab));
                      switch (tab) {
                        case AppTab.home:
                          context.go(AppRoutes.home);
                          break;
                        case AppTab.deities:
                          context.go(AppRoutes.deities);
                          break;
                        case AppTab.library:
                          context.go(AppRoutes.library);
                          break;
                        case AppTab.niyam:
                          context.go(AppRoutes.niyam);
                          break;
                        case AppTab.search:
                          context.go(AppRoutes.search);
                          break;
                        case AppTab.settings:
                          context.go(AppRoutes.settings);
                          break;
                      }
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
                    child: const Text('🪔', style: TextStyle(fontSize: 18)),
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
                  context.go(AppRoutes.search);
                },
              ),
              const SizedBox(width: 6),
              AccessibleIconButton(
                icon: const Icon(Icons.bookmarks_outlined, size: 18, color: AppColors.textSecondary),
                semanticLabel: l10n.semanticsTabNiyam,
                onTap: () {
                  context.read<NavigationBloc>().add(const ChangeTabEvent(AppTab.niyam));
                  context.go(AppRoutes.niyam);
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
    if (path.startsWith(AppRoutes.deities)) return AppTab.deities;
    if (path.startsWith(AppRoutes.library)) return AppTab.library;
    if (path.startsWith(AppRoutes.niyam)) return AppTab.niyam;
    if (path.startsWith(AppRoutes.search)) return AppTab.search;
    if (path.startsWith(AppRoutes.settings)) return AppTab.settings;
    return AppTab.home;
  }

  String _routeForTab(AppTab tab) {
    switch (tab) {
      case AppTab.home:
        return AppRoutes.home;
      case AppTab.deities:
        return AppRoutes.deities;
      case AppTab.library:
        return AppRoutes.library;
      case AppTab.niyam:
        return AppRoutes.niyam;
      case AppTab.search:
        return AppRoutes.search;
      case AppTab.settings:
        return AppRoutes.settings;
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
    return '🚩 ${l10n.appName} • $dayName';
  }

  String _getTimeGreeting(BuildContext context) {
    final hour = DateTime.now().hour;
    final l10n = AppLocalizations.of(context);
    if (hour >= 4 && hour < 11) {
      return '${l10n.morningRoutine} • ${l10n.tabNiyam}';
    } else if (hour >= 11 && hour < 16) {
      return '${l10n.appName} • ${l10n.appTagline}';
    } else if (hour >= 16 && hour < 20) {
      return '${l10n.eveningRoutine} • ${l10n.tabNiyam}';
    } else {
      return '${l10n.appName} • ${l10n.recite}';
    }
  }
}

