import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import '../constants/app_colors.dart';
import '../router/app_router.dart';
import '../../features/navigation/presentation/bloc/navigation_bloc.dart';
import '../../shared/widgets/paper/paper_bottom_nav.dart';

/// The five-tab shell: the page, with the bottom navigation over it. Each page
/// brings its own header.
class FigmaScaffold extends StatelessWidget {
  final Widget body;

  const FigmaScaffold({super.key, required this.body});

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
          // Dark icons on the paper pages, whatever page was shown before.
          child: AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.dark,
            child: Scaffold(
              backgroundColor: AppColors.paper,
              body: SafeArea(
                bottom: false,
                child: Stack(
                  children: [
                    Positioned.fill(child: body),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: PaperBottomNav(
                        activeTab: currentTab,
                        onTabSelected: (tab) {
                          context.read<NavigationBloc>().add(
                            ChangeTabEvent(tab),
                          );
                          context.go(_routeForTab(tab));
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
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
}
