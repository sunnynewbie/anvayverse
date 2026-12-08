import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/localization/bloc/locale_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/paper/paper.dart';
import '../../../navigation/presentation/bloc/navigation_bloc.dart';
import '../bloc/home/katha_home_bloc.dart';
import '../bloc/home/katha_home_event.dart';
import '../bloc/home/katha_home_state.dart';
import '../widgets/home/katha_home_view.dart';

class KathaHomePage extends StatefulWidget {
  final bool showAppBar;

  const KathaHomePage({super.key, this.showAppBar = true});

  @override
  State<KathaHomePage> createState() => _KathaHomePageState();
}

class _KathaHomePageState extends State<KathaHomePage> {
  @override
  void initState() {
    super.initState();
    context.read<KathaHomeBloc>().add(const LoadKathaHomeEvent());
  }

  void _handleBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  /// Opens [location], then picks up the new reading position.
  Future<void> _open(String location) async {
    await context.push(location);
    if (mounted) {
      context.read<KathaHomeBloc>().add(const LoadKathaHomeEvent(silent: true));
    }
  }

  void _openTab(AppTab tab, String route) {
    if (widget.showAppBar) {
      _open(route);
      return;
    }
    context.read<NavigationBloc>().add(ChangeTabEvent(tab));
    context.go(route);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final activeLanguage = context.watch<LocaleBloc>().state.locale.languageCode;

    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBack(context);
      },
      child: Scaffold(
        backgroundColor: AppColors.paper,
        body: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            color: AppColors.saffron,
            onRefresh: () async {
              context.read<KathaHomeBloc>().add(const LoadKathaHomeEvent());
            },
            child: BlocBuilder<KathaHomeBloc, KathaHomeState>(
              builder: (context, state) {
                if (state is KathaHomeError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 16,
                        children: [
                          Text(
                            state.message,
                            textAlign: TextAlign.center,
                            style: AppTypography.body(16, weight: FontWeight.w700),
                          ),
                          PrimaryPillButton(
                            label: l10n.kathaRetry,
                            onPressed: () => context
                                .read<KathaHomeBloc>()
                                .add(const LoadKathaHomeEvent()),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                if (state is! KathaHomeLoaded) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.saffron),
                  );
                }

                return KathaHomeView(
                  data: state.data,
                  languageCode: activeLanguage,
                  onBack: widget.showAppBar ? () => _handleBack(context) : null,
                  // The tab bar floats over the bottom of the home tab.
                  bottomPadding: widget.showAppBar ? 24 : 96,
                  onSearch: () => _openTab(AppTab.search, AppRoutes.kathaSearch),
                  onSaved: () => _openTab(AppTab.bookmarks, AppRoutes.kathaBookmarks),
                  onRead: (id) => _open('/katha/story/$id/read'),
                  onListen: (id) => _open('/katha/story/$id/read?listen=1'),
                  onSelectWorld: (id) =>
                      context.read<KathaHomeBloc>().add(SelectKathaWorldEvent(id)),
                  onSeeAll: (id) => _open('/katha/universe/$id'),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
