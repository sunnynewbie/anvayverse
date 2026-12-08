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
import '../../domain/entities/story.dart';
import '../../domain/entities/universe.dart';
import '../bloc/home/katha_home_bloc.dart';
import '../bloc/home/katha_home_event.dart';
import '../bloc/home/katha_home_state.dart';
import '../widgets/katha_progressive_image.dart';
import '../widgets/katha_story_row.dart';

/// The lessons offered as shortcuts into search.
const _themes = [
  'themeFriendship',
  'themeCleverness',
  'themeKindness',
  'themeGreed',
  'themeCourage',
  'themeJustice',
  'themeTrust',
];

/// The same one all day, moving on through worlds and stories each day.
T pickOfDay<T>(List<T> items, DateTime day) =>
    items[DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay %
        items.length];

class KathaExplorePage extends StatefulWidget {
  final bool showAppBar;
  final DateTime Function() today;

  const KathaExplorePage({
    super.key,
    this.showAppBar = true,
    this.today = DateTime.now,
  });

  @override
  State<KathaExplorePage> createState() => _KathaExplorePageState();
}

class _KathaExplorePageState extends State<KathaExplorePage> {
  Future<KathaStory?>? _storyOfDay;

  @override
  void initState() {
    super.initState();
    // Reached by a link, the home tab may never have loaded the worlds.
    final bloc = context.read<KathaHomeBloc>();
    if (bloc.state is KathaHomeInitial) bloc.add(const LoadKathaHomeEvent());
  }

  Future<KathaStory?> _loadStoryOfDay(List<KathaUniverse> universes) async {
    if (universes.isEmpty) return null;
    final universe = pickOfDay(universes, widget.today());
    final stories =
        await context.read<KathaHomeBloc>().getKathaHomeUseCase.storiesOf(universe.id);
    return stories.isEmpty ? null : pickOfDay(stories, widget.today());
  }

  void _search(String query) {
    context.read<NavigationBloc>().add(const ChangeTabEvent(AppTab.search));
    context.go('${AppRoutes.kathaSearch}?q=${Uri.encodeQueryComponent(query)}');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = context.watch<LocaleBloc>().state.locale.languageCode;

    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<KathaHomeBloc, KathaHomeState>(
          builder: (context, state) {
            if (state is KathaHomeError) {
              return Center(
                child: PrimaryPillButton(
                  label: l10n.kathaRetry,
                  onPressed: () =>
                      context.read<KathaHomeBloc>().add(const LoadKathaHomeEvent()),
                ),
              );
            }
            if (state is! KathaHomeLoaded) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.saffron),
              );
            }
            final universes = state.data.universes;
            _storyOfDay ??= _loadStoryOfDay(universes);

            return ListView(
              padding: EdgeInsets.fromLTRB(20, 18, 20, widget.showAppBar ? 24 : 96),
              children: [
                Row(
                  spacing: 8,
                  children: [
                    if (widget.showAppBar)
                      CircleIconButton(
                        icon: const PaperIcon(PaperIcons.chevronLeft, size: 18),
                        semanticLabel: l10n.story('goBack'),
                        onPressed: () => context.canPop()
                            ? context.pop()
                            : context.go(AppRoutes.katha),
                      ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.story('worldsTitle'),
                            style: AppTypography.display(28, height: 1.15),
                          ),
                          Text(
                            l10n.story('worldsSubtitle'),
                            style: AppTypography.body(15, color: AppColors.muted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                for (var i = 0; i < universes.length; i += 2)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 12,
                        children: [
                          Expanded(child: _worldCard(l10n, universes[i], language)),
                          Expanded(
                            child: i + 1 < universes.length
                                ? _worldCard(l10n, universes[i + 1], language)
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 6),
                Text(l10n.story('browseByLesson'), style: AppTypography.display(18)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final theme in _themes)
                      ActionChip(
                        label: Text(l10n.story(theme)),
                        onPressed: () => _search(l10n.story(theme)),
                        materialTapTargetSize: MaterialTapTargetSize.padded,
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                        backgroundColor: AppColors.card,
                        side: const BorderSide(color: AppColors.line),
                        shape: const StadiumBorder(),
                        labelStyle: AppTypography.body(
                          14,
                          weight: FontWeight.w600,
                          height: 1.2,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                FutureBuilder<KathaStory?>(
                  future: _storyOfDay,
                  builder: (context, snapshot) => snapshot.data == null
                      ? const SizedBox.shrink()
                      : _storyCard(l10n, snapshot.data!, language),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _worldCard(AppLocalizations l10n, KathaUniverse universe, String language) {
    final name = universe.getShortTitle(language);
    // The other two scripts, so the world is recognised in any of them.
    final scripts = {universe.titleGu, universe.titleHi}
        .map(KathaUniverse.shorten)
        .where((t) => t.isNotEmpty && t != name)
        .join(' · ');
    return PaperCard(
      radius: 18,
      padding: EdgeInsets.zero,
      onTap: () => context.push('/katha/universe/${universe.id}'),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ExcludeSemantics(
              child: KathaProgressiveImage(
                assetUrl: universe.coverAssetUrl,
                images: universe.images,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: AppTypography.display(16, height: 1.2)),
                  if (scripts.isNotEmpty) Text(scripts, style: AppTypography.meta()),
                  if (universe.storiesCount > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        l10n.story('storiesCount', {'n': universe.storiesCount}),
                        style: AppTypography.body(
                          12,
                          weight: FontWeight.w700,
                          color: AppColors.forest,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _storyCard(AppLocalizations l10n, KathaStory story, String language) {
    final title = story.getTitle(language);
    void open() => context.push('/katha/story/${story.id}', extra: story);
    return Material(
      color: AppColors.forest,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: open,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            spacing: 12,
            children: [
              KathaThumb(
                width: 96,
                url: story.coverAssetUrl,
                images: story.images,
                version: story.contentVersion,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.story('storyOfDay'),
                      style: AppTypography.eyebrow(
                        color: AppColors.forestOnDark,
                        languageCode: l10n.locale.languageCode,
                      ),
                    ),
                    Text(
                      title,
                      style: AppTypography.body(
                        15,
                        weight: FontWeight.w700,
                        color: AppColors.paper,
                      ),
                    ),
                  ],
                ),
              ),
              CircleIconButton(
                icon: const PaperIcon(PaperIcons.arrowRight, size: 18),
                semanticLabel: l10n.story('openStory', {'title': title}),
                background: AppColors.paper,
                foreground: AppColors.forest,
                borderColor: AppColors.paper,
                onPressed: open,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
