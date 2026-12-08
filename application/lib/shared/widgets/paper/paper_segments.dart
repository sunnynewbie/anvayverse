import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';

/// A segmented control on a chip track. With [inkSelection] the selected
/// segment is ink with white text, as in the language picker.
class SegmentedPills<T> extends StatelessWidget {
  const SegmentedPills({
    super.key,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onChanged,
    this.semanticLabelOf,
    this.inkSelection = false,
    this.expand = true,
  });

  final List<T> values;
  final T selected;
  final String Function(T) labelOf;
  final String Function(T)? semanticLabelOf;
  final ValueChanged<T> onChanged;
  final bool inkSelection;

  /// Share the available width equally; otherwise hug the labels.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.chip,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          children: [
            for (final value in values)
              expand ? Expanded(child: _segment(value)) : _segment(value),
          ],
        ),
      ),
    );
  }

  Widget _segment(T value) {
    final isSelected = value == selected;
    final background = !isSelected
        ? Colors.transparent
        : (inkSelection ? AppColors.ink : AppColors.card);
    final foreground = !isSelected
        ? AppColors.muted
        : (inkSelection ? Colors.white : AppColors.ink);
    void select() => onChanged(value);

    return Semantics(
      label: (semanticLabelOf ?? labelOf)(value),
      button: true,
      selected: isSelected,
      onTap: select,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: select,
        child: Container(
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(11),
            boxShadow: isSelected && !inkSelection
                ? const [
                    BoxShadow(
                      color: Color(0x1F2A1E14),
                      blurRadius: 4,
                      offset: Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Center(
            widthFactor: 1,
            child: Text(
              labelOf(value),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.body(
                14,
                weight: FontWeight.w700,
                color: foreground,
                height: 1.3,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// ગુ · हि · EN, read out by their full language names.
class LanguageSegment extends StatelessWidget {
  const LanguageSegment({
    super.key,
    required this.languageCode,
    required this.onChanged,
  });

  static const _labels = {'gu': 'ગુ', 'hi': 'हि', 'en': 'EN'};
  static const _names = {'gu': 'ગુજરાતી', 'hi': 'हिन्दी', 'en': 'English'};

  final String languageCode;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedPills<String>(
      values: _labels.keys.toList(),
      selected: languageCode,
      labelOf: (code) => _labels[code]!,
      semanticLabelOf: (code) => _names[code]!,
      onChanged: onChanged,
      inkSelection: true,
      expand: false,
    );
  }
}
