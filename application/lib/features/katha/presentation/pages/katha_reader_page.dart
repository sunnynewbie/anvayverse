import 'package:bhaktivaani/core/network/api_endpoints.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/localization/bloc/locale_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../bloc/reader/katha_reader_bloc.dart';
import '../bloc/reader/katha_reader_event.dart';
import '../bloc/reader/katha_reader_state.dart';
import '../../domain/entities/content_block.dart';
import '../widgets/katha_reel_segment_card.dart';
import '../widgets/katha_story_completion_card.dart';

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
  final PageController _pageController = PageController();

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
    _pageController.dispose();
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
      canPop: context.canPop(),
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
              backgroundColor: Color(0xFF0F0C09),
              body: Center(child: CircularProgressIndicator(color: AppColors.saffron)),
            );
          }

          if (state is KathaReaderError) {
            return Scaffold(
              backgroundColor: const Color(0xFF0F0C09),
              appBar: AppBar(
                backgroundColor: const Color(0xFF0F0C09),
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: AppColors.saffron),
                  onPressed: () => _handleBack(context),
                ),
              ),
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline_rounded, size: 48, color: AppColors.saffron),
                      const SizedBox(height: 12),
                      Text(
                        state.message,
                        style: AppTypography.cardTitle.copyWith(color: Colors.white),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.saffron,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          final lang = context.read<LocaleBloc>().state.locale.languageCode;
                          context.read<KathaReaderBloc>().add(
                                StartStoryReaderEvent(storyId: widget.storyId, languageCode: lang),
                              );
                        },
                        child: const Text('ફરી પ્રયાસ કરો (Retry)'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          if (state is KathaReaderLoaded) {
            final story = state.story;
            final segments = state.segments;

            return Scaffold(
              backgroundColor: const Color(0xFF0A0705),
              body: PageView.builder(
                controller: _pageController,
                scrollDirection: Axis.vertical,
                physics: const ClampingScrollPhysics(),
                itemCount: segments.length + 1,
                onPageChanged: (index) {
                  if (index < segments.length) {
                    context.read<KathaReaderBloc>().add(
                          UpdateVisibleSegmentEvent(index),
                        );

                    // Precache next segment artwork for 120fps snap
                    if (index + 1 < segments.length && mounted) {
                      final nextBlocks = segments[index + 1].getBlocksForLanguage(state.activeLanguage);
                      for (final b in nextBlocks) {
                        if (b.type == ContentBlockType.illustration) {
                          final url = b.fullWebp ?? b.assetUrl;
                          if (url != null && url.isNotEmpty) {
                            final fullUrl = (url.startsWith('http://') || url.startsWith('https://'))
                                ? url
                                : '${ApiEndpoints.defaultBaseUrl}/${url.startsWith('/') ? url.substring(1) : url}';
                            precacheImage(NetworkImage(fullUrl), context);
                          }
                          break;
                        }
                      }
                    }
                  }
                },
                itemBuilder: (context, index) {
                  // 1. REEL SEGMENT VIEWPORT CARDS
                  if (index < segments.length) {
                    final segment = segments[index];
                    final isBookmarked = state.bookmarkedSegmentIds.contains(segment.id);

                    return KathaReelSegmentCard(
                      story: story,
                      segment: segment,
                      segmentIndex: index,
                      totalSegments: segments.length,
                      activeLanguage: state.activeLanguage,
                      fontSize: state.fontSize,
                      isBookmarked: isBookmarked,
                      onToggleBookmark: () {
                        context.read<KathaReaderBloc>().add(
                              BookmarkCurrentSegmentEvent(segment.id),
                            );
                      },
                      onShareStory: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '“${story.getTitle(state.activeLanguage)}” કથા શેર કરી રહ્યાં છીએ...',
                            ),
                            backgroundColor: AppColors.saffronDark,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        );
                      },
                      onStepFontSize: (delta) {
                        context.read<KathaReaderBloc>().add(
                              StepReaderFontSizeEvent(delta),
                            );
                      },
                      onChangeLanguage: (newLang) {
                        context.read<KathaReaderBloc>().add(
                              ChangeReaderLanguageEvent(newLang),
                            );
                      },
                      onOpenSources: () {
                        context.push('/katha/story/${story.id}/sources');
                      },
                      onOpenReport: () {
                        context.push(
                          '/katha/report?storyId=${story.id}&segmentId=${segment.id}',
                        );
                      },
                      onClose: () => _handleBack(context),
                      onNextSegment: () {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 380),
                          curve: Curves.easeOutCubic,
                        );
                      },
                    );
                  }

                  // 2. CELEBRATORY YOUTH STORY COMPLETION HUB
                  return KathaStoryCompletionCard(
                    story: story,
                    activeLanguage: state.activeLanguage,
                    totalSegments: segments.length,
                    onReadAgain: () {
                      _pageController.animateToPage(
                        0,
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeInOutCubic,
                      );
                    },
                    onReturnToUniverse: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/katha/universe/${story.universeId}');
                      }
                    },
                    onShareStory: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '✨ “${story.getTitle(state.activeLanguage)}” નું સુંદર સ્ટોરી કાર્ડ શેર માટે તૈયાર છે!',
                          ),
                          backgroundColor: AppColors.saffronDark,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      );
                    },
                    onClose: () => _handleBack(context),
                  );
                },
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
