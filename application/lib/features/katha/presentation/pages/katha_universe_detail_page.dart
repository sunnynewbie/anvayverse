import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/localization/bloc/locale_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/paper/paper.dart';
import '../../domain/entities/reading_position.dart';
import '../../domain/entities/story.dart';
import '../../domain/entities/universe.dart';
import '../../domain/usecases/katha_reading_position_usecase.dart';
import '../bloc/universe/katha_universe_bloc.dart';
import '../bloc/universe/katha_universe_event.dart';
import '../bloc/universe/katha_universe_state.dart';
import '../widgets/home/katha_home_view.dart' show storyMeta;
import '../widgets/katha_progressive_image.dart';
import '../widgets/katha_story_row.dart';

enum _Filter { all, toRead, finished }

class KathaUniverseDetailPage extends StatefulWidget {
  final String universeId;
  final KathaReadingPositionUseCase? positions;

  const KathaUniverseDetailPage({
    super.key,
    required this.universeId,
    this.positions,
  });

  @override
  State<KathaUniverseDetailPage> createState() => _KathaUniverseDetailPageState();
}

class _KathaUniverseDetailPageState extends State<KathaUniverseDetailPage> {
  late final KathaReadingPositionUseCase _positionsUseCase =
      widget.positions ?? sl<KathaReadingPositionUseCase>();
  Map<String, KathaReadingPosition> _positions = const {};
  _Filter _filter = _Filter.all;

  @override
  void initState() {
    super.initState();
    context.read<KathaUniverseBloc>().add(LoadKathaUniverseEvent(widget.universeId));
    _loadPositions();
  }

  Future<void> _loadPositions() async {
    final saved = (await _positionsUseCase.getReadingPositions()).dataOrNull ?? [];
    if (mounted) setState(() => _positions = {for (final p in saved) p.storyId: p});
  }

  /// The filters and the progress bar count every story, so every page is
  /// fetched. A failed page leaves [KathaUniverseDetails.currentPage] as it was,
  /// so it is not asked for again in a loop.
  void _loadRest(KathaUniverseState state) {
    if (state is KathaUniverseLoaded && state.details.hasMore) {
      context.read<KathaUniverseBloc>().add(LoadMoreKathaStoriesEvent(widget.universeId));
    }
  }

  void _back() =>
      context.canPop() ? context.pop() : context.go(AppRoutes.katha);

  Future<void> _open(KathaStory story) async {
    await context.push('/katha/story/${story.id}', extra: story);
    if (mounted) await _loadPositions();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = context.watch<LocaleBloc>().state.locale.languageCode;

    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: AppColors.paper,
        body: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.dark,
          child: SafeArea(
            child: BlocConsumer<KathaUniverseBloc, KathaUniverseState>(
              listenWhen: (before, after) =>
                  before is! KathaUniverseLoaded ||
                  after is KathaUniverseLoaded &&
                      after.details.currentPage != before.details.currentPage,
              listener: (_, state) => _loadRest(state),
              builder: (context, state) {
                if (state is KathaUniverseError) {
                  return SafeArea(
                    child: Stack(
                      children: [
                        Positioned(top: 12, left: 12, child: _backButton(l10n)),
                        Center(
                          child: PrimaryPillButton(
                            label: l10n.kathaRetry,
                            onPressed: () => context
                                .read<KathaUniverseBloc>()
                                .add(LoadKathaUniverseEvent(widget.universeId)),
                          ),
                        ),
                      ],
                    ),
                  );
                }
                if (state is! KathaUniverseLoaded) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.saffron),
                  );
                }
                return _content(l10n, state, language);
              },
            ),
          ),
        ),

      ),
    );
  }

  Widget _backButton(AppLocalizations l10n) => CircleIconButton(
        icon: const PaperIcon(PaperIcons.chevronLeft, size: 18),
        semanticLabel: l10n.story('goBack'),
        onPressed: _back,
      );

  Widget _content(
    AppLocalizations l10n,
    KathaUniverseLoaded state,
    String language,
  ) {
    final universe = state.details.universe;
    final stories = state.details.stories;
    bool finished(KathaStory s) => _positions[s.id]?.isFinished ?? false;
    final read = stories.where(finished).length;
    final total = universe.storiesCount > stories.length
        ? universe.storiesCount
        : stories.length;
    final shown = [
      for (final story in stories)
        if (_filter == _Filter.all || finished(story) == (_filter == _Filter.finished))
          story,
    ];

    return ListView(
      padding: const EdgeInsets.only(bottom: 20),
      children: [
        _hero(l10n, universe),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              _title(universe, language),
              if (universe.getShortDescription(language).isNotEmpty)
                Text(
                  universe.getShortDescription(language),
                  style: AppTypography.body(15, color: AppColors.inkSoft),
                ),
              Row(
                spacing: 10,
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: total == 0 ? 0 : read / total,
                        minHeight: 6,
                        color: AppColors.forest,
                        backgroundColor: AppColors.track,
                      ),
                    ),
                  ),
                  Text(
                    l10n.story('readProgress', {'read': read, 'total': total}),
                    style: AppTypography.body(
                      13,
                      weight: FontWeight.w700,
                      color: AppColors.forest,
                    ),
                  ),
                ],
              ),
              SegmentedPills<_Filter>(
                values: _Filter.values,
                selected: _filter,
                expand: true,
                labelOf: (f) => switch (f) {
                  _Filter.all => l10n.story('filterAll', {'n': total}),
                  _Filter.toRead => l10n.story('toRead'),
                  _Filter.finished => l10n.story('finished'),
                },
                onChanged: (f) => setState(() => _filter = f),
              ),
              const SizedBox(height: 0),
              for (final story in shown) _row(l10n, story, language),
              if (state.isLoadingMore)
                const Center(
                  child: CircularProgressIndicator(color: AppColors.saffron),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _hero(AppLocalizations l10n, KathaUniverse universe) {
    return Stack(
      children: [
        ExcludeSemantics(
          child: KathaProgressiveImage(
            assetUrl: universe.coverAssetUrl,
            images: universe.images,
          ),
        ),
        Positioned(
          top: 12,
          left: 12,
          child: _backButton(l10n),
        ),
      ],
    );
  }

  Widget _title(KathaUniverse universe, String language) {
    final name = universe.getTitle(language);
    // The name in a second script: Gujarati, or Hindi when reading Gujarati.
    final other = language == 'gu' ? universe.titleHi : universe.titleGu;
    return Wrap(
      spacing: 10,
      crossAxisAlignment: WrapCrossAlignment.end,
      children: [
        Text(name, style: AppTypography.display(28, height: 1.15)),
        if (other.isNotEmpty && other != name)
          Text(
            other,
            style: AppTypography.body(
              18,
              weight: FontWeight.w600,
              color: AppColors.muted,
            ),
          ),
      ],
    );
  }

  Widget _row(AppLocalizations l10n, KathaStory story, String language) {
    final position = _positions[story.id];
    final (status, label) = position == null
        ? (StoryStatus.unread, l10n.story('badgeNew'))
        : position.isFinished
            ? (StoryStatus.read, l10n.story('badgeRead'))
            : (
                StoryStatus.inProgress,
                l10n.story('badgeScene', {
                  'n': position.segmentIndex + 1,
                  'total': position.totalSegments,
                }),
              );
    return KathaStoryRow(
      thumb: KathaThumb(
        width: 80,
        url: story.coverAssetUrl,
        images: story.images,
        version: story.contentVersion,
      ),
      title: '${story.displayOrder}. ${story.getTitle(language)}',
      titleLines: 2,
      meta: storyMeta(l10n, story),
      trailing: StatusBadge(status: status, label: label),
      onTap: () => _open(story),
    );
  }
}
