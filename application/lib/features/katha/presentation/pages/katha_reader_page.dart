import 'package:bhaktivaani/core/network/api_endpoints.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/localization/bloc/locale_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../domain/entities/content_block.dart';
import '../../domain/entities/story.dart';
import '../bloc/reader/katha_reader_bloc.dart';
import '../bloc/reader/katha_reader_event.dart';
import '../bloc/reader/katha_reader_state.dart';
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
  // Built once the story is loaded, so it can open on the saved scene.
  PageController? _pageController;
  late String _activeStoryId;

  String _resolveInitialLanguage(BuildContext context) {
    final rawLang = context.read<LocaleBloc>().state.locale.languageCode.toLowerCase();
    return (rawLang == 'gu' || rawLang == 'hi' || rawLang == 'en')
        ? rawLang
        : (rawLang == 'sa' || rawLang == 'mr' ? 'hi' : 'gu');
  }

  @override
  void initState() {
    super.initState();
    _activeStoryId = widget.storyId;
    final lang = _resolveInitialLanguage(context);
    context.read<KathaReaderBloc>().add(
          StartStoryReaderEvent(storyId: _activeStoryId, languageCode: lang),
        );
  }

  @override
  void didUpdateWidget(KathaReaderPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.storyId != widget.storyId) {
      _activeStoryId = widget.storyId;
      final lang = _resolveInitialLanguage(context);
      context.read<KathaReaderBloc>().add(
            StartStoryReaderEvent(storyId: _activeStoryId, languageCode: lang),
          );
    }
  }

  @override
  void dispose() {
    _pageController?.dispose();
    super.dispose();
  }

  void _releasePageController() {
    final old = _pageController;
    if (old == null) return;
    _pageController = null;
    // The outgoing PageView still holds it until this frame ends.
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  void _handleBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.katha);
    }
  }

  void _openNextStory(KathaStory nextStory, String languageCode) {
    setState(() {
      _activeStoryId = nextStory.id;
    });
    context.read<KathaReaderBloc>().add(
          StartStoryReaderEvent(
            storyId: nextStory.id,
            languageCode: languageCode,
            initialStory: nextStory,
          ),
        );
  }

  void _precacheUrl(String? url) {
    if (url == null || url.isEmpty || !mounted) return;
    final fullUrl = (url.startsWith('http://') || url.startsWith('https://'))
        ? url
        : '${ApiEndpoints.defaultBaseUrl}/${url.startsWith('/') ? url.substring(1) : url}';
    precacheImage(NetworkImage(fullUrl), context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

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
              (state is KathaReaderLoaded && state.story.id != _activeStoryId)) {
            _releasePageController();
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
                          final lang = _resolveInitialLanguage(context);
                          context.read<KathaReaderBloc>().add(
                                StartStoryReaderEvent(storyId: _activeStoryId, languageCode: lang),
                              );
                        },
                        child: Text(l10n.kathaRetry),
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
            final nextStory = state.nextStory;
            final hasNextStory = nextStory != null;
            final pageController = _pageController ??= PageController(
              initialPage: state.currentSegmentIndex,
              keepPage: false,
            );

            return Scaffold(
              backgroundColor: const Color(0xFF0A0705),
              body: PageView.builder(
                controller: pageController,
                scrollDirection: Axis.vertical,
                physics: const ClampingScrollPhysics(),
                itemCount: segments.length + (hasNextStory ? 2 : 1),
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
                          _precacheUrl(b.fullWebp ?? b.assetUrl);
                          break;
                        }
                      }
                    } else if (index == segments.length - 1 && hasNextStory) {
                      _precacheUrl(nextStory.images?['fullWebp'] as String? ?? nextStory.coverAssetUrl);
                    }
                  } else if (index == segments.length + 1 && hasNextStory) {
                    // Swiped up past the completion card → jump straight into Scene 1 of the next story
                    _openNextStory(nextStory, state.activeLanguage);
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
                        final storyTitle = story.getTitle(state.activeLanguage);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('“$storyTitle” — ${l10n.kathaReaderSharing}'),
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
                        // Sync both App Locale and Reader BLoC
                        context.read<LocaleBloc>().add(ChangeLocaleEvent(Locale(newLang)));
                        context.read<KathaReaderBloc>().add(ChangeReaderLanguageEvent(newLang));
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
                        pageController.nextPage(
                          duration: const Duration(milliseconds: 380),
                          curve: Curves.easeOutCubic,
                        );
                      },
                    );
                  }

                  // 2. CELEBRATORY STORY COMPLETION CARD (with Next Up preview & swipe-up cue)
                  if (index == segments.length) {
                    return KathaStoryCompletionCard(
                      story: story,
                      activeLanguage: state.activeLanguage,
                      totalSegments: segments.length,
                      nextStory: nextStory,
                      onNextStory: hasNextStory
                          ? () => _openNextStory(nextStory, state.activeLanguage)
                          : null,
                      onReadAgain: () {
                        pageController.animateToPage(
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
                        final storyTitle = story.getTitle(state.activeLanguage);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('✨ “$storyTitle” — ${l10n.kathaReaderShareReady}'),
                            backgroundColor: AppColors.saffronDark,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        );
                      },
                      onClose: () => _handleBack(context),
                    );
                  }

                  // 3. CONTINUOUS SWIPE-UP HANDOFF PAGE (triggers _openNextStory on landing)
                  return const ColoredBox(
                    color: Color(0xFF0A0705),
                    child: Center(
                      child: CircularProgressIndicator(color: AppColors.saffron),
                    ),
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
