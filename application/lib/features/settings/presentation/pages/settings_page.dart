import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_info.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/localization/app_locale.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/localization/bloc/locale_bloc.dart';
import '../../../../core/notifications/story_reminder.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/paper/paper.dart';
import '../../../katha/data/repositories/reader_prefs_repository.dart';
import '../../../katha/domain/entities/reader_prefs.dart';
import '../../../katha/domain/repositories/katha_repository.dart';
import '../../../katha/domain/usecases/download_world_usecase.dart';
import '../../../katha/presentation/widgets/katha_progressive_image.dart';
import '../../../katha/presentation/widgets/reader/katha_reading_settings_sheet.dart';
import '../widgets/download_worlds_sheet.dart';

class SettingsPage extends StatefulWidget {
  final KathaRepository? repository;

  final StoryReminder? reminder;

  const SettingsPage({super.key, this.repository, this.reminder});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final KathaRepository _repository =
      widget.repository ?? sl<KathaRepository>();
  final _prefsStore = KathaReaderPrefsRepository();
  KathaReaderPrefs _prefs = const KathaReaderPrefs();
  late final StoryReminder _reminder = widget.reminder ?? StoryReminder();
  bool _reminderOn = false;
  int _downloaded = 0;

  @override
  void initState() {
    super.initState();
    _prefsStore.load().then((prefs) {
      if (mounted) setState(() => _prefs = prefs);
    });
    _reminder.isOn().then((on) {
      if (mounted) setState(() => _reminderOn = on);
    });
  }

  Future<void> _setReminder(bool on) async {
    if (!on) {
      setState(() => _reminderOn = false);
      return _reminder.turnOff();
    }
    final l10n = AppLocalizations.of(context);
    final set = await _reminder.turnOn(l10n.locale);
    if (!mounted) return;
    setState(() => _reminderOn = set);
    if (!set) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.story('reminderDenied'))));
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _countDownloads(context.watch<LocaleBloc>().state.storyLanguage);
  }

  Future<void> _countDownloads(String language) async {
    final worlds = await DownloadWorldUseCase.downloaded(language);
    if (mounted) setState(() => _downloaded = worlds.length);
  }

  void _save(KathaReaderPrefs prefs) {
    setState(() => _prefs = prefs);
    _prefsStore.save(prefs);
  }

  void _setLanguage(Locale locale) {
    final bloc = context.read<LocaleBloc>();
    // A language with no stories of its own would hand the reader another one.
    // Keep the language being read instead.
    if (bloc.state.storyChoice == null && !LocaleState.hasStories(locale)) {
      bloc.add(ChangeStoryLanguageEvent(bloc.state.storyLanguage));
    }
    bloc.add(ChangeLocaleEvent(locale));
  }

  Future<void> _sheet(WidgetBuilder builder) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: true,
    backgroundColor: AppColors.card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (sheet) => SafeArea(top: false, child: builder(sheet)),
  );

  Future<void> _readingSettings() => _sheet(
    (_) => StatefulBuilder(
      builder: (context, setSheetState) => KathaReadingSettings(
        prefs: _prefs,
        onChanged: (prefs) {
          _save(prefs);
          setSheetState(() {});
        },
      ),
    ),
  );

  Future<void> _appLanguage(String current) => _sheet((sheet) {
    final l10n = AppLocalizations.of(sheet);
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final item in AppLocale.all)
            ListTile(
              title: Text(item.nativeName, style: AppTypography.body(17)),
              subtitle: Text(
                // The story screens are written in these three only.
                const {'en', 'gu', 'hi'}.contains(item.code)
                    ? item.englishName
                    : '${item.englishName} · ${l10n.story('partlyTranslated')}',
                style: AppTypography.meta(),
              ),
              selected: item.code == current,
              trailing: item.code == current
                  ? const PaperIcon(
                      PaperIcons.checkCircle,
                      color: AppColors.forest,
                    )
                  : null,
              onTap: () {
                _setLanguage(item.locale);
                Navigator.of(sheet).pop();
              },
            ),
        ],
      ),
    );
  });

  Future<void> _downloads(String language) async {
    await _sheet(
      (_) => DownloadWorldsSheet(
        repository: _repository,
        languageCode: language,
        savePicture: _savePicture,
      ),
    );
    if (mounted) await _countDownloads(language);
  }

  Future<void> _savePicture(KathaPicture picture) async {
    final source = KathaProgressiveImage.cacheSource(
      assetUrl: picture.url,
      images: picture.images,
      version: picture.version,
    );
    if (source == null || !mounted) return;
    await precacheImage(
      CachedNetworkImageProvider(source.url, cacheKey: source.key),
      context,
      onError: (_, _) {},
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final code = context.watch<LocaleBloc>().state.locale.languageCode;
    final storyLanguage = context.watch<LocaleBloc>().state.storyLanguage;
    final appLanguage = AppLocale.all.where((l) => l.code == code).firstOrNull;
    final themeName = l10n.story(switch (_prefs.theme) {
      ReaderTheme.paper => 'themePaper',
      ReaderTheme.sepia => 'themeSepia',
      ReaderTheme.night => 'themeNight',
    });

    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 96),
          children: [
            Text(
              l10n.story('settingsTitle'),
              style: AppTypography.display(28, height: 1.15),
            ),
            _section(l10n.story('sectionLanguage'), [
              _row(
                l10n.story('storyLanguage'),
                trailing: LanguageSegment(
                  languageCode: storyLanguage,
                  onChanged: (language) => context.read<LocaleBloc>().add(
                    ChangeStoryLanguageEvent(language),
                  ),
                ),
              ),
              _row(
                l10n.story('appLanguage'),
                value: appLanguage?.nativeName ?? code,
                onTap: () => _appLanguage(code),
              ),
            ]),
            _section(l10n.story('sectionReading'), [
              _row(
                l10n.story('textAndColour'),
                value: '${_prefs.fontSize.round()} · $themeName',
                onTap: _readingSettings,
              ),
              _switchRow(
                l10n.story('autoPlay'),
                _prefs.autoPlayNarration,
                (on) => _save(_prefs.copyWith(autoPlayNarration: on)),
              ),
              _switchRow(
                l10n.story('keepScreenOn'),
                _prefs.keepScreenOn,
                (on) => _save(_prefs.copyWith(keepScreenOn: on)),
              ),
            ]),
            _section(l10n.story('sectionOffline'), [
              _row(
                l10n.story('downloadStories'),
                value: _downloaded == 0
                    ? ''
                    : l10n.story(
                        _downloaded == 1
                            ? 'oneWorldDownloaded'
                            : 'worldsDownloaded',
                        {'n': _downloaded},
                      ),
                onTap: () => _downloads(storyLanguage),
              ),
              _row(
                l10n.story('reminder'),
                value: MaterialLocalizations.of(context).formatTimeOfDay(
                  const TimeOfDay(hour: StoryReminder.hour, minute: 0),
                ),
                trailing: PaperSwitch(
                  value: _reminderOn,
                  semanticLabel: l10n.story('reminder'),
                  onChanged: _setReminder,
                ),
              ),
            ]),
            _section(l10n.story('sectionAbout', {'version': appVersionShort}), [
              _row(
                l10n.story('howWeRetell'),
                onTap: () => context.push(AppRoutes.kathaRetelling),
              ),
              _row(
                l10n.story('privacy'),
                onTap: () => context.push(AppRoutes.privacy),
              ),
              _row(
                l10n.story('reportProblem'),
                onTap: () => context.push(AppRoutes.kathaReport),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _section(String title, List<Widget> rows) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          Text(
            title,
            style: AppTypography.body(
              13,
              weight: FontWeight.w700,
              color: AppColors.muted,
            ),
          ),
          PaperCard(
            radius: 16,
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final (i, row) in rows.indexed) ...[
                  if (i > 0)
                    const Divider(
                      height: 1,
                      indent: 14,
                      endIndent: 14,
                      color: AppColors.chip,
                    ),
                  row,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// A label with either a control or, when it opens something, a value and an
  /// arrow.
  Widget _row(
    String label, {
    String value = '',
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Row(
            spacing: 8,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.body(15, weight: FontWeight.w700),
                ),
              ),
              if (value.isNotEmpty)
                Text(
                  value,
                  style: AppTypography.body(14, color: AppColors.muted),
                ),
              if (onTap != null)
                const PaperIcon(
                  PaperIcons.chevronRight,
                  size: 16,
                  color: AppColors.muted,
                ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }

  Widget _switchRow(String label, bool value, ValueChanged<bool> onChanged) =>
      _row(
        label,
        trailing: PaperSwitch(
          value: value,
          semanticLabel: label,
          onChanged: onChanged,
        ),
      );
}
