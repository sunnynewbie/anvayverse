import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_typography.dart';
import '../../../../../core/localization/app_localizations.dart';
import '../../../../../shared/widgets/paper/paper.dart';
import '../../../domain/entities/reader_prefs.dart';
import '../../bloc/reader/katha_reader_bloc.dart';
import '../../bloc/reader/katha_reader_event.dart';
import '../../bloc/reader/katha_reader_state.dart';

/// Opens the reading settings over the reader. Changes apply and save at once.
Future<void> showReadingSettings(BuildContext context, KathaReaderBloc bloc) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.card,
    barrierColor: const Color(0x8C2A1E14),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (context) => BlocBuilder<KathaReaderBloc, KathaReaderState>(
      bloc: bloc,
      builder: (context, state) {
        if (state is! KathaReaderLoaded) return const SizedBox.shrink();
        return SafeArea(
          top: false,
          child: KathaReadingSettings(
            prefs: state.prefs,
            onChanged: (prefs) => bloc.add(UpdateReaderPrefsEvent(prefs)),
          ),
        );
      },
    ),
  );
}

class KathaReadingSettings extends StatelessWidget {
  const KathaReadingSettings({
    super.key,
    required this.prefs,
    required this.onChanged,
  });

  final KathaReaderPrefs prefs;
  final ValueChanged<KathaReaderPrefs> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = prefs.theme;
    const spacingKeys = ['compact', 'comfortable', 'airy'];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.lineStrong,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Text(l10n.story('reading'), style: AppTypography.display(22)),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).maybePop(),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.ink,
                  foregroundColor: AppColors.card,
                  minimumSize: const Size(64, 44),
                  textStyle: AppTypography.body(14, weight: FontWeight.w700, height: 1.2),
                ),
                child: Text(l10n.story('done')),
              ),
            ],
          ),
          Container(
            constraints: const BoxConstraints(maxHeight: 116),
            clipBehavior: Clip.hardEdge,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: theme.background,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.line),
            ),
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${l10n.story('preview')} · ',
                    style: TextStyle(color: theme.accent, fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: l10n.story('previewText')),
                ],
              ),
              style: AppTypography.body(
                prefs.fontSize,
                color: theme.text,
                height: prefs.lineHeight,
              ),
            ),
          ),
          _group(
            l10n.story('textSize'),
            Row(
              spacing: 10,
              children: [
                _sizeButton('A−', 15, l10n.story('smallerText'), -1),
                Expanded(
                  child: LinearProgressIndicator(
                    value: (prefs.fontSize - KathaReaderPrefs.minFontSize) /
                        (KathaReaderPrefs.maxFontSize - KathaReaderPrefs.minFontSize),
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(3),
                    color: AppColors.saffron,
                    backgroundColor: AppColors.track,
                  ),
                ),
                SizedBox(
                  width: 32,
                  child: Text(
                    '${prefs.fontSize.round()}',
                    textAlign: TextAlign.center,
                    style: AppTypography.body(14, weight: FontWeight.w700),
                  ),
                ),
                _sizeButton('A+', 20, l10n.story('largerText'), 1),
              ],
            ),
          ),
          _group(
            l10n.story('pageColour'),
            Row(
              spacing: 10,
              children: [
                for (final option in ReaderTheme.values)
                  Expanded(child: _themeTile(l10n, option)),
              ],
            ),
          ),
          _group(
            l10n.story('lineSpacing'),
            SegmentedPills<double>(
              values: KathaReaderPrefs.lineHeights,
              selected: prefs.lineHeight,
              expand: true,
              labelOf: (value) => l10n.story(
                spacingKeys[KathaReaderPrefs.lineHeights.indexOf(value)],
              ),
              onChanged: (value) => onChanged(prefs.copyWith(lineHeight: value)),
            ),
          ),
          Column(
            children: [
              _toggle(
                l10n.story('autoPlay'),
                l10n.story('autoPlayHint'),
                prefs.autoPlayNarration,
                (value) => onChanged(prefs.copyWith(autoPlayNarration: value)),
              ),
              _toggle(
                l10n.story('autoAdvance'),
                l10n.story('autoAdvanceHint'),
                prefs.autoAdvance,
                (value) => onChanged(prefs.copyWith(autoAdvance: value)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _group(String label, Widget child) => Column(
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

  Widget _sizeButton(String text, double fontSize, String label, int step) {
    final next = prefs.copyWith(fontSize: prefs.fontSize + step);
    final onTap = next == prefs ? null : () => onChanged(next);
    return Semantics(
      label: label,
      button: true,
      enabled: onTap != null,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: AppColors.paper,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 48,
            height: 44,
            child: Center(child: Text(text, style: AppTypography.display(fontSize))),
          ),
        ),
      ),
    );
  }

  Widget _themeTile(AppLocalizations l10n, ReaderTheme option) {
    final selected = option == prefs.theme;
    final label = l10n.story(
      switch (option) {
        ReaderTheme.paper => 'themePaper',
        ReaderTheme.sepia => 'themeSepia',
        ReaderTheme.night => 'themeNight',
      },
    );
    void pick() => onChanged(prefs.copyWith(theme: option));
    return Semantics(
      label: label,
      button: true,
      selected: selected,
      onTap: pick,
      excludeSemantics: true,
      child: Material(
        color: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: selected ? AppColors.saffron : AppColors.line,
            width: 2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: pick,
          child: SizedBox(
            height: 56,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 8,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: option.background,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.lineStrong),
                  ),
                  child: Text('Aa', style: AppTypography.display(12, color: option.text)),
                ),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body(14, weight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _toggle(String label, String hint, bool value, ValueChanged<bool> onToggle) {
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.chip)),
      ),
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTypography.body(15, weight: FontWeight.w700)),
                Text(hint, style: AppTypography.meta()),
              ],
            ),
          ),
          PaperSwitch(value: value, semanticLabel: label, onChanged: onToggle),
        ],
      ),
    );
  }
}
