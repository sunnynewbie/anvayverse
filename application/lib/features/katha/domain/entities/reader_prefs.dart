import 'package:equatable/equatable.dart';

import '../../../../core/constants/app_colors.dart';

/// How the reader looks and behaves, as chosen in the reading settings.
class KathaReaderPrefs extends Equatable {
  static const double minFontSize = 14;
  static const double maxFontSize = 30;

  /// Compact, comfortable and airy.
  static const List<double> lineHeights = [1.45, 1.65, 1.9];

  final double fontSize;
  final ReaderTheme theme;
  final double lineHeight;
  final bool autoPlayNarration;

  /// Turn to the next scene when the narration of this one ends.
  final bool autoAdvance;

  final bool keepScreenOn;

  const KathaReaderPrefs({
    this.keepScreenOn = true,
    this.fontSize = 18,
    this.theme = ReaderTheme.paper,
    this.lineHeight = 1.65,
    this.autoPlayNarration = false,
    this.autoAdvance = false,
  });

  KathaReaderPrefs copyWith({
    double? fontSize,
    ReaderTheme? theme,
    double? lineHeight,
    bool? autoPlayNarration,
    bool? autoAdvance,
    bool? keepScreenOn,
  }) {
    return KathaReaderPrefs(
      fontSize: (fontSize ?? this.fontSize).clamp(minFontSize, maxFontSize),
      theme: theme ?? this.theme,
      lineHeight: lineHeight ?? this.lineHeight,
      autoPlayNarration: autoPlayNarration ?? this.autoPlayNarration,
      autoAdvance: autoAdvance ?? this.autoAdvance,
      keepScreenOn: keepScreenOn ?? this.keepScreenOn,
    );
  }

  Map<String, dynamic> toJson() => {
        'fontSize': fontSize,
        'theme': theme.name,
        'lineHeight': lineHeight,
        'autoPlayNarration': autoPlayNarration,
        'autoAdvance': autoAdvance,
        'keepScreenOn': keepScreenOn,
      };

  factory KathaReaderPrefs.fromJson(Map<String, dynamic> json) {
    const defaults = KathaReaderPrefs();
    return defaults.copyWith(
      fontSize: (json['fontSize'] as num?)?.toDouble(),
      theme: ReaderTheme.values.where((t) => t.name == json['theme']).firstOrNull,
      lineHeight: (json['lineHeight'] as num?)?.toDouble(),
      autoPlayNarration: json['autoPlayNarration'] as bool?,
      autoAdvance: json['autoAdvance'] as bool?,
      keepScreenOn: json['keepScreenOn'] as bool?,
    );
  }

  @override
  List<Object?> get props =>
      [fontSize, theme, lineHeight, autoPlayNarration, autoAdvance, keepScreenOn];
}
