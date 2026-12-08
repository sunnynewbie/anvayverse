import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/localization/app_locale.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/localization/bloc/locale_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/paper/paper.dart';
import '../../domain/entities/report.dart';
import '../../domain/entities/scene_helpers.dart';
import '../../domain/entities/segment.dart';
import '../../domain/entities/story.dart';
import '../../domain/repositories/katha_repository.dart';
import '../bloc/report/katha_report_bloc.dart';
import '../bloc/report/katha_report_event.dart';
import '../bloc/report/katha_report_state.dart';
import '../widgets/katha_story_row.dart';

const _categoryKeys = {
  KathaReportCategory.factualInaccuracy: 'catFactual',
  KathaReportCategory.translationIssue: 'catTranslation',
  KathaReportCategory.illustrationIssue: 'catPicture',
  KathaReportCategory.inappropriateContent: 'catInappropriate',
  KathaReportCategory.brokenSourceLink: 'catLink',
  KathaReportCategory.incorrectEditionOrTranslator: 'catEdition',
  KathaReportCategory.missingAttribution: 'catCredit',
  KathaReportCategory.other: 'catOther',
};

class KathaReportPage extends StatefulWidget {
  final String? storyId;
  final String? segmentId;
  final KathaRepository? repository;

  const KathaReportPage({
    super.key,
    this.storyId,
    this.segmentId,
    this.repository,
  });

  @override
  State<KathaReportPage> createState() => _KathaReportPageState();
}

class _KathaReportPageState extends State<KathaReportPage> {
  final TextEditingController _description = TextEditingController();
  KathaReportCategory? _category;

  /// The report sent from this visit; the bloc may still hold an earlier one.
  String? _sentId;

  KathaStory? _story;
  List<KathaSegment> _segments = const [];

  @override
  void initState() {
    super.initState();
    _loadContext();
  }

  Future<void> _loadContext() async {
    final storyId = widget.storyId;
    if (storyId == null || storyId.isEmpty) return;
    final repository = widget.repository ?? sl<KathaRepository>();
    final language = context.read<LocaleBloc>().state.locale.languageCode;
    final story = (await repository.getStory(storyId)).dataOrNull;
    final segments = widget.segmentId == null
        ? null
        : (await repository.getStoryFeed(storyId, languageCode: language)).dataOrNull;
    if (mounted) {
      setState(() {
        _story = story;
        _segments = segments ?? const [];
      });
    }
  }

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  void _close() =>
      context.canPop() ? context.pop() : context.go(AppRoutes.katha);

  void _send(String language) {
    // Unique across devices: the server dedupes on it.
    final id =
        'rep-${DateTime.now().millisecondsSinceEpoch}-${Random().nextInt(0x7fffffff)}';
    setState(() => _sentId = id);
    context.read<KathaReportBloc>().add(
          SubmitReportEvent(
            KathaReport(
              id: id,
              universeId: _story?.universeId,
              storyId: widget.storyId,
              segmentId: widget.segmentId,
              category: _category!,
              description: _description.text.trim(),
              languageCode: language,
              createdAt: DateTime.now(),
            ),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = context.watch<LocaleBloc>().state.locale.languageCode;

    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Scaffold(
        backgroundColor: AppColors.paper,
        body: SafeArea(
          child: BlocConsumer<KathaReportBloc, KathaReportState>(
            listener: (context, state) {
              if (state is KathaReportError && _sentId != null) {
                setState(() => _sentId = null);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.story('reportFailed'))),
                );
              }
            },
            builder: (context, state) {
              final sent =
                  state is KathaReportSuccess && state.reportId == _sentId;
              return Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    Row(
                      spacing: 12,
                      children: [
                        CircleIconButton(
                          icon: const PaperIcon(PaperIcons.close, size: 18),
                          semanticLabel: l10n.story('close'),
                          onPressed: _close,
                        ),
                        Expanded(
                          child: Text(
                            l10n.story('reportProblem'),
                            style: AppTypography.display(22),
                          ),
                        ),
                      ],
                    ),
                    Expanded(
                      child: sent
                          ? _thanks(l10n)
                          : _form(l10n, language, sending: _sentId != null),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _form(AppLocalizations l10n, String language, {required bool sending}) {
    final ready = _category != null && !sending;
    return CustomScrollView(
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              if (_story != null) _contextCard(l10n, _story!, language),
              _labelled(
                l10n.story('whatsWrong'),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final entry in _categoryKeys.entries)
                      _chip(l10n.story(entry.value), entry.key),
                  ],
                ),
              ),
              _labelled(
                l10n.story('tellMore'),
                TextField(
                  controller: _description,
                  minLines: 4,
                  maxLines: 4,
                  maxLength: 2000,
                  style: AppTypography.body(15),
                  decoration: InputDecoration(
                    hintText: l10n.story('tellHint'),
                    hintStyle: AppTypography.body(15, color: AppColors.muted),
                    counterText: '',
                    filled: true,
                    fillColor: AppColors.card,
                    enabledBorder: _border(AppColors.lineStrong),
                    focusedBorder: _border(AppColors.saffron),
                  ),
                ),
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  FilledButton(
                    onPressed: ready ? () => _send(language) : null,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      backgroundColor: AppColors.saffron,
                      foregroundColor: AppColors.card,
                      disabledBackgroundColor: AppColors.lineStrong,
                      disabledForegroundColor: AppColors.inkSoft,
                      textStyle: AppTypography.body(16, weight: FontWeight.w700),
                    ),
                    child: Text(l10n.story('sendReport')),
                  ),
                  Text(
                    l10n.story('reportNote'),
                    textAlign: TextAlign.center,
                    style: AppTypography.meta(),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color),
      );

  Widget _labelled(String label, Widget child) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Text(
            label,
            style: AppTypography.body(13, weight: FontWeight.w700, color: AppColors.muted),
          ),
          child,
        ],
      );

  Widget _chip(String label, KathaReportCategory category) {
    final selected = category == _category;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _category = category),
      showCheckmark: false,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      backgroundColor: AppColors.card,
      selectedColor: AppColors.forest,
      side: BorderSide(
        color: selected ? AppColors.forest : AppColors.line,
        width: 1.5,
      ),
      shape: const StadiumBorder(),
      labelStyle: AppTypography.body(
        14,
        weight: FontWeight.w600,
        color: selected ? AppColors.card : AppColors.ink,
        height: 1.2,
      ),
    );
  }

  Widget _contextCard(AppLocalizations l10n, KathaStory story, String language) {
    final index = _segments.indexWhere((s) => s.id == widget.segmentId);
    final art = sceneArt(story, index < 0 ? null : _segments[index], language);
    final name =
        AppLocale.all.where((l) => l.code == language).firstOrNull?.nativeName;
    return PaperCard(
      radius: 16,
      padding: const EdgeInsets.all(8),
      child: Row(
        spacing: 12,
        children: [
          KathaThumb(
            width: 80,
            url: art.url,
            images: art.images,
            version: story.contentVersion,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  [
                    story.getTitle(language),
                    if (index >= 0) l10n.story('sceneN', {'n': index + 1}),
                  ].join(' · '),
                  style: AppTypography.body(15, weight: FontWeight.w700, height: 1.3),
                ),
                Text(
                  l10n.story('readingIn', {'language': name ?? language}),
                  style: AppTypography.meta(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _thanks(AppLocalizations l10n) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Column(
          spacing: 12,
          children: [
            Container(
              width: 72,
              height: 72,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.forestTint,
                shape: BoxShape.circle,
              ),
              child: const PaperIcon(
                PaperIcons.checkCircle,
                size: 32,
                color: AppColors.onForestTint,
              ),
            ),
            Text(l10n.story('thankYou'), style: AppTypography.display(24)),
            Text(
              l10n.story('reportSent', {'what': l10n.story(_categoryKeys[_category]!)}),
              textAlign: TextAlign.center,
              style: AppTypography.body(15, color: AppColors.inkSoft, height: 1.5),
            ),
            PrimaryPillButton(
              label: l10n.story(widget.storyId == null ? 'close' : 'backToStory'),
              onPressed: _close,
            ),
          ],
        ),
      ),
    );
  }
}
