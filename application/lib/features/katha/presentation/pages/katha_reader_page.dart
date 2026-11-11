import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/localization/bloc/locale_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/accessible_icon_button.dart';
import '../bloc/reader/katha_reader_bloc.dart';
import '../bloc/reader/katha_reader_event.dart';
import '../bloc/reader/katha_reader_state.dart';
import '../widgets/katha_content_block_widget.dart';
import '../widgets/katha_reader_dock.dart';

class KathaReaderPage extends StatefulWidget {
  final String storyId;

  const KathaReaderPage({
    super.key,
    required this.storyId,
  });

  @override
  State<KathaReaderPage> createState() => _KathaReaderPageState();
}

class _KathaReaderPageState extends State<KathaReaderPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    final lang = context.read<LocaleBloc>().state.locale.languageCode;
    context.read<KathaReaderBloc>().add(
          StartStoryReaderEvent(storyId: widget.storyId, languageCode: lang),
        );
  }

  @override
  void didUpdateWidget(KathaReaderPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.storyId != widget.storyId) {
      final lang = context.read<LocaleBloc>().state.locale.languageCode;
      context.read<KathaReaderBloc>().add(
            StartStoryReaderEvent(storyId: widget.storyId, languageCode: lang),
          );
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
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
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBack(context);
      },
      child: BlocBuilder<KathaReaderBloc, KathaReaderState>(
        builder: (context, state) {
          if (state is KathaReaderLoading ||
              state is KathaReaderInitial ||
              (state is KathaReaderLoaded && state.story.id != widget.storyId)) {
            return const Scaffold(
              backgroundColor: AppColors.pearlSurface,
              body: Center(child: CircularProgressIndicator(color: AppColors.saffron)),
            );
          }

          if (state is KathaReaderError) {
            return Scaffold(
              backgroundColor: AppColors.pearlSurface,
              appBar: AppBar(
                backgroundColor: AppColors.pearlSurface,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: AppColors.saffron),
                  onPressed: () => _handleBack(context),
                ),
              ),
              body: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(state.message, style: AppTypography.cardTitle),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        final lang = context.read<LocaleBloc>().state.locale.languageCode;
                        context.read<KathaReaderBloc>().add(
                              StartStoryReaderEvent(storyId: widget.storyId, languageCode: lang),
                            );
                      },
                      child: const Text('ફરી પ્રયાસ કરો'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is KathaReaderLoaded) {
            final story = state.story;
            final segments = state.segments;
            final currentSeg = segments.isNotEmpty
                ? segments[state.currentSegmentIndex.clamp(0, segments.length - 1)]
                : null;
            final isBookmarked = currentSeg != null &&
                state.bookmarkedSegmentIds.contains(currentSeg.id);

            return Scaffold(
              backgroundColor: AppColors.pearlSurface,
              body: SafeArea(
                bottom: false,
                child: Stack(
                  children: [
                    // 1. CONTINUOUS VERTICAL SCROLLING FEED
                    CustomScrollView(
                      controller: _scrollController,
                      physics: const BouncingScrollPhysics(),
                      slivers: [
                        // Minimalist Reader Header
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                AccessibleIconButton(
                                  icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: AppColors.saffron),
                                  semanticLabel: 'પાછા જાઓ, Back',
                                  onTap: () => _handleBack(context),
                                ),
                                Expanded(
                                  child: Text(
                                    story.getTitle(state.activeLanguage),
                                    style: AppTypography.headerTitle.copyWith(fontSize: 14),
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                AccessibleIconButton(
                                  icon: const Icon(Icons.source_outlined, size: 20, color: AppColors.saffron),
                                  semanticLabel: 'સ્રોત માહિતી, Sources',
                                  onTap: () => context.push('/katha/story/${story.id}/sources'),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Segment Content Blocks
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                if (index < segments.length) {
                                  final segment = segments[index];
                                  final blocks = segment.getBlocksForLanguage(state.activeLanguage);

                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 24),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        if (segment.getTitle(state.activeLanguage) != null) ...[
                                          Text(
                                            segment.getTitle(state.activeLanguage)!,
                                            style: AppTypography.heroTitle.copyWith(
                                              fontSize: state.fontSize + 1,
                                              color: AppColors.templeMaroon,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                        ],
                                        ...blocks.map((b) => KathaContentBlockWidget(
                                              block: b,
                                              fontSize: state.fontSize,
                                            )),
                                        const Divider(height: 32, color: AppColors.border),
                                      ],
                                    ),
                                  );
                                }

                                // READER END SCREEN (Section 5.5: Offers Read Again and Return to Universe only)
                                return _buildStoryEndScreen(context, story, state.activeLanguage);
                              },
                              childCount: segments.length + 1,
                            ),
                          ),
                        ),
                      ],
                    ),

                    // 2. FLOATING READER DOCK (Hands-Free / Font Size / Bookmark / Share / Report)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 12,
                      child: KathaReaderDock(
                        currentFontSize: state.fontSize,
                        isSegmentBookmarked: isBookmarked,
                        activeLanguage: state.activeLanguage,
                        onDecreaseFont: () {
                          context.read<KathaReaderBloc>().add(const StepReaderFontSizeEvent(-1.0));
                        },
                        onIncreaseFont: () {
                          context.read<KathaReaderBloc>().add(const StepReaderFontSizeEvent(1.0));
                        },
                        onToggleBookmark: () {
                          if (currentSeg != null) {
                            context.read<KathaReaderBloc>().add(
                                  BookmarkCurrentSegmentEvent(currentSeg.id),
                                );
                          }
                        },
                        onShareStory: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '“${story.getTitle(state.activeLanguage)}” કથા શેર કરી રહ્યાં છીએ...',
                              ),
                              backgroundColor: AppColors.saffronDark,
                            ),
                          );
                        },
                        onReport: () {
                          context.push(
                            '/katha/report?storyId=${story.id}&segmentId=${currentSeg?.id ?? ""}',
                          );
                        },
                        onChangeLanguage: (newLang) {
                          context.read<KathaReaderBloc>().add(ChangeReaderLanguageEvent(newLang));
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildStoryEndScreen(BuildContext context, dynamic story, String lang) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      margin: const EdgeInsets.only(top: 16, bottom: 40),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Text('॥ ઇતિ શ્રી કથા સંપૂર્ણા ॥', style: AppTypography.heroTitle),
          const SizedBox(height: 6),
          Text(
            lang == 'gu'
                ? 'આ કથા અહીં પૂર્ણ થાય છે.'
                : 'This major story reaches its conclusion.',
            style: AppTypography.cardSubtitle,
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.saffron,
                    side: const BorderSide(color: AppColors.saffron),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    _scrollController.animateTo(
                      0,
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeOut,
                    );
                  },
                  child: Text(lang == 'gu' ? 'ફરીથી વાંચો (Read Again)' : 'Read Again'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.saffron,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/katha/universe/${story.universeId}');
                    }
                  },
                  child: Text(lang == 'gu' ? 'સંગ્રહ પર પાછા જાઓ' : 'Return to Universe'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
