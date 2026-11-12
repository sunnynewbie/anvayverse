import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/localization/bloc/locale_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../bloc/home/katha_home_bloc.dart';
import '../bloc/home/katha_home_event.dart';
import '../bloc/home/katha_home_state.dart';
import '../widgets/katha_app_bar.dart';
import '../widgets/katha_universe_card.dart';

class KathaExplorePage extends StatefulWidget {
  const KathaExplorePage({super.key});

  @override
  State<KathaExplorePage> createState() => _KathaExplorePageState();
}

class _KathaExplorePageState extends State<KathaExplorePage> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    if (maxScroll - currentScroll <= 300) {
      context.read<KathaHomeBloc>().add(const LoadMoreKathaUniversesEvent());
    }
  }

  void _handleBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.katha);
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeLanguage = context.watch<LocaleBloc>().state.locale.languageCode;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBack(context);
      },
      child: Scaffold(
        backgroundColor: AppColors.pearlSurface,
        appBar: KathaAppBar(
          title: activeLanguage == 'gu' ? 'સમગ્ર સંગ્રહ' : 'All Universes',
          subtitle: 'રામાયણ, મહાભારત, પુરાણો અને પ્રાચીન જ્ઞાન',
          onBack: () => _handleBack(context),
        ),
        body: BlocBuilder<KathaHomeBloc, KathaHomeState>(
          builder: (context, state) {
            if (state is KathaHomeLoading || state is KathaHomeInitial) {
              return const Center(child: CircularProgressIndicator(color: AppColors.saffron));
            }

            if (state is KathaHomeError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(state.message, style: AppTypography.cardTitle),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => context.read<KathaHomeBloc>().add(const LoadKathaHomeEvent()),
                      child: const Text('ફરી પ્રયાસ કરો'),
                    ),
                  ],
                ),
              );
            }

            if (state is KathaHomeLoaded) {
              final universes = state.data.universes;
              return CustomScrollView(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.all(16),
                    sliver: SliverGrid(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.76,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final universe = universes[index];
                          return KathaUniverseCard(
                            universe: universe,
                            activeLanguage: activeLanguage,
                            onTap: () {
                              context.push('/katha/universe/${universe.id}');
                            },
                          );
                        },
                        childCount: universes.length,
                      ),
                    ),
                  ),
                  if (state.isLoadingMore)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.saffron,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
