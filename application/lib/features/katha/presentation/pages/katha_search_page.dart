import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/localization/bloc/locale_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/paper/paper.dart';
import '../../domain/entities/search_results.dart';
import '../../domain/entities/story.dart';
import '../../domain/entities/universe.dart';
import '../../domain/repositories/katha_repository.dart';
import '../../domain/usecases/search_katha_usecase.dart';
import '../widgets/katha_story_row.dart';

enum _Type { all, stories, lines }

/// [text] with every occurrence of any of [terms] marked.
List<TextSpan> highlightMatches(String text, Iterable<String> terms) {
  final pattern = terms.where((t) => t.isNotEmpty).map(RegExp.escape).join('|');
  if (pattern.isEmpty) return [TextSpan(text: text)];
  final spans = <TextSpan>[];
  text.splitMapJoin(
    RegExp(pattern, caseSensitive: false),
    onMatch: (m) {
      spans.add(TextSpan(
        text: m[0],
        style: const TextStyle(backgroundColor: AppColors.highlight),
      ));
      return '';
    },
    onNonMatch: (plain) {
      if (plain.isNotEmpty) spans.add(TextSpan(text: plain));
      return '';
    },
  );
  return spans;
}

class KathaSearchPage extends StatefulWidget {
  final bool showAppBar;
  final String? initialQuery;
  final KathaRepository? repository;

  const KathaSearchPage({
    super.key,
    this.showAppBar = true,
    this.initialQuery,
    this.repository,
  });

  @override
  State<KathaSearchPage> createState() => _KathaSearchPageState();
}

class _KathaSearchPageState extends State<KathaSearchPage> {
  late final KathaRepository _repository = widget.repository ?? sl<KathaRepository>();
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialQuery);
  final FocusNode _focus = FocusNode();

  Timer? _debounce;
  KathaSearchResults? _results;
  List<KathaUniverse> _universes = const [];

  /// The query the results (or the failure) are for.
  String _searched = '';
  bool _loading = false;
  bool _failed = false;
  _Type _type = _Type.all;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
    _repository.getUniverses().then((result) {
      if (mounted) setState(() => _universes = result.dataOrNull ?? const []);
    });
    if (_controller.text.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _search());
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onChanged(String _) {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), _search);
  }

  Future<void> _search() async {
    _debounce?.cancel();
    final query = _controller.text.trim();
    if (query.isEmpty) {
      setState(() {
        _results = null;
        _searched = '';
        _loading = false;
        _failed = false;
      });
      return;
    }
    final language = context.read<LocaleBloc>().state.locale.languageCode;
    setState(() {
      _searched = query;
      _loading = true;
      _failed = false;
    });
    final results =
        (await SearchKathaUseCase(_repository)(query, languageCode: language)).dataOrNull;
    // A later search has taken over.
    if (!mounted || query != _searched) return;
    setState(() {
      _results = results;
      _loading = false;
      _failed = results == null;
    });
  }

  void _clear() {
    _controller.clear();
    _search();
    _focus.requestFocus();
  }

  void _back() =>
      context.canPop() ? context.pop() : context.go(AppRoutes.katha);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = context.watch<LocaleBloc>().state.locale.languageCode;

    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        bottom: false,
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.fromLTRB(20, 18, 20, widget.showAppBar ? 24 : 96),
          children: [
            Row(
              spacing: 8,
              children: [
                if (widget.showAppBar)
                  CircleIconButton(
                    icon: const PaperIcon(PaperIcons.chevronLeft, size: 18),
                    semanticLabel: l10n.story('goBack'),
                    onPressed: _back,
                  ),
                Expanded(child: _field(l10n)),
              ],
            ),
            const SizedBox(height: 12),
            ..._body(l10n, language),
          ],
        ),
      ),
    );
  }

  Widget _field(AppLocalizations l10n) {
    return Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.only(left: 16, right: 4),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: _focus.hasFocus ? AppColors.saffron : AppColors.line,
          width: 2,
        ),
      ),
      child: Row(
        spacing: 10,
        children: [
          const PaperIcon(PaperIcons.search, size: 20, color: AppColors.muted),
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focus,
              onChanged: _onChanged,
              onSubmitted: (_) => _search(),
              textInputAction: TextInputAction.search,
              style: AppTypography.body(17),
              decoration: InputDecoration.collapsed(
                hintText: l10n.story('storySearchHint'),
                hintStyle: AppTypography.body(15, color: AppColors.muted),
              ),
            ),
          ),
          if (_controller.text.isNotEmpty)
            IconButton(
              tooltip: l10n.story('clearSearch'),
              onPressed: _clear,
              style: IconButton.styleFrom(backgroundColor: AppColors.chip),
              icon: const PaperIcon(PaperIcons.close, size: 16, color: AppColors.ink),
            ),
        ],
      ),
    );
  }

  List<Widget> _body(AppLocalizations l10n, String language) {
    if (_loading) {
      return const [
        Padding(
          padding: EdgeInsets.only(top: 32),
          child: Center(child: CircularProgressIndicator(color: AppColors.saffron)),
        ),
      ];
    }
    Widget message(String text) => Padding(
          padding: const EdgeInsets.only(top: 24),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: AppTypography.body(15, color: AppColors.muted),
          ),
        );
    if (_failed) return [message(l10n.story('searchFailed'))];
    final results = _results;
    if (results == null) return const [];
    if (results.isEmpty) return [message(l10n.story('storyNoResults', {'q': _searched}))];

    final terms = [_searched, ...results.alsoMatched];
    final byId = {for (final s in results.stories) s.id: s};
    final stories = _type == _Type.lines ? const <KathaStory>[] : results.stories;
    final quotes = _type == _Type.stories ? const <KathaQuote>[] : results.quotes;

    return [
      Align(
        alignment: Alignment.centerLeft,
        child: SegmentedPills<_Type>(
          values: _Type.values,
          selected: _type,
          inkSelection: true,
          labelOf: (type) => l10n.story(
            switch (type) {
              _Type.all => 'typeAll',
              _Type.stories => 'typeStories',
              _Type.lines => 'typeLines',
            },
            {
              'n': switch (type) {
                _Type.all => results.stories.length + results.quotes.length,
                _Type.stories => results.stories.length,
                _Type.lines => results.quotes.length,
              },
            },
          ),
          onChanged: (type) => setState(() => _type = type),
        ),
      ),
      if (results.alsoMatched.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Text(
            l10n.story('alsoMatching', {'words': results.alsoMatched.join(', ')}),
            style: AppTypography.meta(),
          ),
        ),
      if (stories.isNotEmpty) ...[
        _heading(l10n.story('sectionStories')),
        for (final story in stories)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _storyRow(l10n, story, results, terms, language),
          ),
      ],
      if (quotes.isNotEmpty) ...[
        _heading(l10n.story('sectionLines')),
        for (final quote in quotes)
          if (byId[quote.storyId] case final story?)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _quoteCard(l10n, quote, story, terms, language),
            ),
      ],
    ];
  }

  Widget _heading(String text) => Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 8),
        child: Text(text, style: AppTypography.display(17)),
      );

  Widget _storyRow(
    AppLocalizations l10n,
    KathaStory story,
    KathaSearchResults results,
    List<String> terms,
    String language,
  ) {
    final world =
        _universes.where((u) => u.id == story.universeId).firstOrNull?.getShortTitle(language);
    final titles = '${story.titleEn}\n${story.titleGu}\n${story.titleHi}'.toLowerCase();
    final scene = results.sceneMatches[story.id];
    final where = terms.any((t) => titles.contains(t.toLowerCase()))
        ? l10n.story('inTitle')
        : scene != null
            ? l10n.story('inScene', {'n': scene})
            : null;
    return KathaStoryRow(
      thumb: KathaThumb(
        width: 80,
        url: story.coverAssetUrl,
        images: story.images,
        version: story.contentVersion,
      ),
      title: story.getTitle(language),
      meta: [?world, ?where].join(' · '),
      onTap: () => context.push('/katha/story/${story.id}', extra: story),
    );
  }

  Widget _quoteCard(
    AppLocalizations l10n,
    KathaQuote quote,
    KathaStory story,
    List<String> terms,
    String language,
  ) {
    return PaperCard(
      radius: 16,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: () => context.push(
        '/katha/story/${story.id}/read?segment=${Uri.encodeQueryComponent(quote.segmentId)}',
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          if (quote.isLesson)
            Text(
              l10n.story('lessonEyebrow'),
              style: AppTypography.eyebrow(
                color: AppColors.saffronText,
                languageCode: language,
              ),
            ),
          Text.rich(
            TextSpan(children: highlightMatches(quote.text, terms)),
            style: AppTypography.body(15, height: 1.5),
          ),
          Text(
            [
              story.getTitle(language),
              if (!quote.isLesson && quote.sceneNumber != null)
                l10n.story('sceneN', {'n': quote.sceneNumber!}),
            ].join(' · '),
            style: AppTypography.body(12, weight: FontWeight.w700, color: AppColors.forest),
          ),
        ],
      ),
    );
  }
}
