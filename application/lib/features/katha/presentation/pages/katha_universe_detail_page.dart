import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/localization/bloc/locale_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../bloc/universe/katha_universe_bloc.dart';
import '../bloc/universe/katha_universe_event.dart';
import '../bloc/universe/katha_universe_state.dart';
import '../widgets/katha_app_bar.dart';
import '../widgets/katha_progressive_image.dart';
import '../widgets/katha_story_card.dart';

class KathaUniverseDetailPage extends StatefulWidget {
  final String universeId;

  const KathaUniverseDetailPage({
    super.key,
    required this.universeId,
  });

  @override
  State<KathaUniverseDetailPage> createState() => _KathaUniverseDetailPageState();
}

class _KathaUniverseDetailPageState extends State<KathaUniverseDetailPage> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
    context.read<KathaUniverseBloc>().add(LoadKathaUniverseEvent(widget.universeId));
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
      context.read<KathaUniverseBloc>().add(LoadMoreKathaStoriesEvent(widget.universeId));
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
        body: BlocBuilder<KathaUniverseBloc, KathaUniverseState>(
          builder: (context, state) {
            if (state is KathaUniverseLoading || state is KathaUniverseInitial) {
              return Scaffold(
                appBar: KathaAppBar(
                  title: 'કથા સંગ્રહ',
                  onBack: () => _handleBack(context),
                ),
                body: const Center(child: CircularProgressIndicator(color: AppColors.saffron)),
              );
            }

            if (state is KathaUniverseError) {
              return Scaffold(
                appBar: KathaAppBar(
                  title: 'કથા સંગ્રહ',
                  onBack: () => _handleBack(context),
                ),
                body: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(state.message, style: AppTypography.cardTitle),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () => context.read<KathaUniverseBloc>().add(
                              LoadKathaUniverseEvent(widget.universeId),
                            ),
                        child: const Text('ફરી પ્રયાસ કરો'),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (state is KathaUniverseLoaded) {
              final universe = state.details.universe;
              final stories = state.details.stories;
              final title = universe.getTitle(activeLanguage);
              final desc = universe.getLongDescription(activeLanguage);

              return CustomScrollView(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverAppBar(
                    expandedHeight: 220,
                    pinned: true,
                    backgroundColor: AppColors.pearlSurface,
                    leading: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new, size: 20, color: Colors.white),
                      onPressed: () => _handleBack(context),
                    ),
                    flexibleSpace: FlexibleSpaceBar(
                      title: Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          shadows: [
                            Shadow(
                              color: Colors.black87,
                              blurRadius: 8,
                            ),
                          ],
                        ),
                      ),
                      background: Stack(
                        fit: StackFit.expand,
                        children: [
                          KathaProgressiveImage(
                            assetUrl: universe.coverAssetUrl,
                            images: universe.images,
                            altText: title,
                            aspectRatio: 16 / 9,
                            fit: BoxFit.cover,
                          ),
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.black.withValues(alpha: 0.2),
                                  Colors.black.withValues(alpha: 0.8),
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.cardSurface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Text(
                              desc,
                              style: AppTypography.cardSubtitle.copyWith(
                                fontSize: 13,
                                height: 1.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            activeLanguage == 'gu' ? 'પ્રમુખ કથાઓ' : 'Major Stories',
                            style: AppTypography.sectionHeader.copyWith(fontSize: 16),
                          ),
                          const SizedBox(height: 12),
                          ...stories.map((story) {
                            return KathaStoryCard(
                              story: story,
                              activeLanguage: activeLanguage,
                              onTap: () {
                                context.push('/katha/story/${story.id}');
                              },
                            );
                          }),
                          if (state.isLoadingMore) ...[
                            const SizedBox(height: 16),
                            const Center(
                              child: SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.saffron,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],
                        ],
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
