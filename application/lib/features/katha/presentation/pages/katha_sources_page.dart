import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/localization/bloc/locale_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/paper/paper.dart';
import '../../domain/entities/content_block.dart';
import '../../domain/entities/segment.dart';
import '../../domain/entities/source.dart';
import '../../domain/entities/story.dart';
import '../../domain/repositories/katha_repository.dart';

/// The story beats noted as kept from the source, with the scene each is in.
///
/// `covered_in` counts through the whole story: `p3` is its third paragraph and
/// `q1` its first quote.
List<({String text, int? scene})> keptBeats(
  KathaStory story,
  List<KathaSegment> segments,
) {
  final sceneOf = <String, int>{};
  var paragraphs = 0;
  var quotes = 0;
  for (final (i, segment) in segments.indexed) {
    for (final block in segment.getBlocksForLanguage('en')) {
      if (block.type == ContentBlockType.paragraph) {
        sceneOf['p${++paragraphs}'] = i + 1;
      } else if (block.type == ContentBlockType.quote) {
        sceneOf['q${++quotes}'] = i + 1;
      }
    }
  }
  final beats = story.fidelityNotes['beats'];
  return [
    if (beats is List)
      for (final entry in beats)
        if (entry is Map && entry['beat'] is String)
          (
            text: entry['beat'] as String,
            scene: entry['covered_in'] is List
                ? (entry['covered_in'] as List)
                    .map((ref) => sceneOf[ref])
                    .nonNulls
                    .firstOrNull
                : null,
          ),
  ];
}

/// Where a story comes from and what was changed. Without a [storyId] it says
/// how stories are retold in general.
class KathaSourcesPage extends StatefulWidget {
  final String? storyId;
  final KathaRepository? repository;
  final Future<bool> Function(Uri url)? openLink;

  const KathaSourcesPage({
    super.key,
    this.storyId,
    this.repository,
    this.openLink,
  });

  @override
  State<KathaSourcesPage> createState() => _KathaSourcesPageState();
}

class _KathaSourcesPageState extends State<KathaSourcesPage> {
  late final KathaRepository _repository = widget.repository ?? sl<KathaRepository>();
  KathaStory? _story;
  List<KathaSegment> _segments = const [];
  String _worldName = '';
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    if (widget.storyId != null) _load();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    final language = context.read<LocaleBloc>().state.locale.languageCode;
    final story = (await _repository.getStory(widget.storyId!)).dataOrNull;
    if (!mounted) return;
    if (story == null) {
      setState(() => _failed = true);
      return;
    }
    setState(() => _story = story);
    final universe = (await _repository.getUniverse(story.universeId)).dataOrNull;
    // English scenes, as that is what the beats were noted against.
    final segments =
        (await _repository.getStoryFeed(story.id, languageCode: 'en')).dataOrNull;
    if (!mounted) return;
    setState(() {
      _worldName = universe?.getShortTitle(language) ?? '';
      _segments = segments ?? const [];
    });
  }

  void _back() =>
      context.canPop() ? context.pop() : context.go(AppRoutes.katha);

  Future<void> _open(AppLocalizations l10n, String url) async {
    final open = widget.openLink ??
        (Uri uri) => launchUrl(uri, mode: LaunchMode.externalApplication);
    final uri = Uri.tryParse(url);
    var opened = false;
    // Only web links: the address comes from the server.
    if (uri != null && (uri.isScheme('https') || uri.isScheme('http'))) {
      try {
        opened = await open(uri);
      } catch (_) {}
    }
    if (!opened && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.story('openFailed'))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = context.watch<LocaleBloc>().state.locale.languageCode;
    final story = _story;
    final subtitle = story == null
        ? ''
        : [story.getTitle(language), if (_worldName.isNotEmpty) _worldName].join(' · ');

    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: AppColors.paper,
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            children: [
              Row(
                spacing: 12,
                children: [
                  CircleIconButton(
                    icon: const PaperIcon(PaperIcons.chevronLeft, size: 18),
                    semanticLabel: l10n.story('goBack'),
                    onPressed: _back,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.story('sourcesTitle'),
                          style: AppTypography.display(22, height: 1.2),
                        ),
                        if (subtitle.isNotEmpty)
                          Text(subtitle, style: AppTypography.meta()),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ..._body(l10n, language),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _body(AppLocalizations l10n, String language) {
    if (widget.storyId == null) {
      return [
        PaperCard(
          radius: 18,
          padding: const EdgeInsets.all(14),
          child: Text(
            l10n.story('retellingPolicy'),
            style: AppTypography.body(16, height: 1.55),
          ),
        ),
        const SizedBox(height: 20),
        _reportButton(l10n),
      ];
    }
    if (_failed) {
      return [
        Text(
          l10n.story('storyUnavailable'),
          textAlign: TextAlign.center,
          style: AppTypography.body(15),
        ),
        const SizedBox(height: 12),
        Center(child: PrimaryPillButton(label: l10n.kathaRetry, onPressed: _load)),
      ];
    }
    final story = _story;
    if (story == null) {
      return const [
        Center(child: CircularProgressIndicator(color: AppColors.saffron)),
      ];
    }
    final beats = keptBeats(story, _segments);
    final note = story.getRetellingNote(language);

    return [
      for (final source in story.sources)
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: _sourceCard(l10n, source, language),
        ),
      if (beats.isNotEmpty) ...[
        Text(l10n.story('beatsKept'), style: AppTypography.display(17)),
        const SizedBox(height: 8),
        for (final (i, beat) in beats.indexed) _beat(l10n, i + 1, beat.text, beat.scene),
        const SizedBox(height: 8),
      ],
      if (note.isNotEmpty)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.chip,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 4,
            children: [
              Text(
                l10n.story('whatWeChanged'),
                style: AppTypography.eyebrow(
                  color: AppColors.inkSoft,
                  languageCode: language,
                ),
              ),
              Text(note, style: AppTypography.body(14, height: 1.5)),
            ],
          ),
        ),
      const SizedBox(height: 20),
      _reportButton(l10n),
    ];
  }

  Widget _reportButton(AppLocalizations l10n) {
    final id = widget.storyId;
    return OutlinePillButton(
      label: l10n.story('reportWrong'),
      color: AppColors.saffronText,
      onPressed: () => context.push(
        id == null
            ? AppRoutes.kathaReport
            : '${AppRoutes.kathaReport}?storyId=${Uri.encodeQueryComponent(id)}',
      ),
    );
  }

  Widget _sourceCard(AppLocalizations l10n, KathaSource source, String language) {
    final edition = [
      if (source.edition?.isNotEmpty ?? false) source.edition!,
      if (source.publicationYear != null &&
          !(source.edition ?? '').contains('${source.publicationYear}'))
        '${source.publicationYear}',
    ].join(', ');
    final details = [
      (l10n.story('translator'), source.translator),
      (l10n.story('edition'), edition),
      (l10n.story('reference'), source.passageReference),
    ];
    final url = source.sourceUrl;

    return PaperCard(
      radius: 18,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                l10n.story('sourceEyebrow'),
                style: AppTypography.eyebrow(
                  color: AppColors.muted,
                  languageCode: language,
                ),
              ),
              if (source.publicDomainStatus)
                StatusBadge(status: StoryStatus.read, label: l10n.story('publicDomain')),
            ],
          ),
          Text(source.workTitle, style: AppTypography.display(18, height: 1.3)),
          Table(
            columnWidths: const {0: IntrinsicColumnWidth(), 1: FlexColumnWidth()},
            children: [
              for (final (label, value) in details)
                if (value != null && value.isNotEmpty)
                  TableRow(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 16),
                        child: Text(
                          label,
                          style: AppTypography.body(14, color: AppColors.muted),
                        ),
                      ),
                      Text(
                        value,
                        style: AppTypography.body(14, weight: FontWeight.w600),
                      ),
                    ],
                  ),
            ],
          ),
          if (url != null && url.isNotEmpty)
            TextButton(
              onPressed: () => _open(l10n, url),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.saffronText,
                padding: EdgeInsets.zero,
                textStyle: AppTypography.body(14, weight: FontWeight.w700),
              ),
              child: Text(
                l10n.story(url.contains('wikisource') ? 'readWikisource' : 'readSource'),
              ),
            ),
        ],
      ),
    );
  }

  Widget _beat(AppLocalizations l10n, int number, String text, int? scene) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.forest,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$number',
              style: AppTypography.body(
                12,
                weight: FontWeight.w700,
                color: AppColors.paper,
                height: 1.2,
              ),
            ),
          ),
          Expanded(
            child: Text.rich(
              TextSpan(
                text: text,
                children: [
                  if (scene != null)
                    TextSpan(
                      text: ' · ${l10n.story('sceneN', {'n': scene})}',
                      style: const TextStyle(color: AppColors.muted),
                    ),
                ],
              ),
              style: AppTypography.body(14, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}
