import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/app_typography.dart';
import '../bloc/reader_event.dart';

enum ShareCardFormat {
  story(aspectRatio: 9 / 16, label: 'Story (9:16)'),
  post(aspectRatio: 1 / 1, label: 'Post (1:1)');

  final double aspectRatio;
  final String label;
  const ShareCardFormat({required this.aspectRatio, required this.label});
}

enum ShareCardTheme {
  kesari(
    name: 'Kesari (Saffron)',
    backgroundGradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFF8C3800), Color(0xFF4A1A00)],
    ),
    textColor: Color(0xFFFFF8F0),
    secondaryTextColor: Color(0xFFFFD4A8),
    accentColor: Color(0xFFFFB066),
    borderColor: Color(0x33FFB066),
    isDark: true,
  ),
  mandir(
    name: 'Mandir (Night)',
    backgroundGradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFF18120C), Color(0xFF0C0906)],
    ),
    textColor: Color(0xFFF7EFE6),
    secondaryTextColor: Color(0xFFD4AF37),
    accentColor: Color(0xFFE5C158),
    borderColor: Color(0x2BD4AF37),
    isDark: true,
  ),
  pavitra(
    name: 'Pavitra (Ivory)',
    backgroundGradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFFFFFBF7), Color(0xFFF4ECE1)],
    ),
    textColor: Color(0xFF241A12),
    secondaryTextColor: Color(0xFF803800),
    accentColor: Color(0xFF964400),
    borderColor: Color(0xFFE8DDD0),
    isDark: false,
  );

  final String name;
  final LinearGradient backgroundGradient;
  final Color textColor;
  final Color secondaryTextColor;
  final Color accentColor;
  final Color borderColor;
  final bool isDark;

  const ShareCardTheme({
    required this.name,
    required this.backgroundGradient,
    required this.textColor,
    required this.secondaryTextColor,
    required this.accentColor,
    required this.borderColor,
    required this.isDark,
  });
}

/// Represents an individual verse stanza passed into the share card
class ShareStanzaItem {
  final int order;
  final String label;
  final String textPrimary;
  final String? textSecondary;

  const ShareStanzaItem({
    required this.order,
    required this.label,
    required this.textPrimary,
    this.textSecondary,
  });
}

/// Common Visual Devotional Card for Shlok, Aarti, Chalisa, Stotra
/// Excludes Katha as Katha has custom illustrated panels.
class SacredShareCard extends StatelessWidget {
  final String workTitleGu;
  final String workTitleEn;
  final String workSlug;
  final List<ShareStanzaItem> stanzas;
  final int totalStanzas;
  final ShareCardFormat format;
  final ShareCardTheme theme;
  final ScriptMode scriptMode;

  SacredShareCard({
    super.key,
    required this.workTitleGu,
    required this.workTitleEn,
    required this.workSlug,
    List<ShareStanzaItem>? stanzas,
    String? stanzaLabel,
    int? stanzaOrder,
    String? textPrimary,
    String? textSecondary,
    required this.totalStanzas,
    this.format = ShareCardFormat.story,
    this.theme = ShareCardTheme.kesari,
    this.scriptMode = ScriptMode.gu,
  }) : stanzas = stanzas ??
            [
              ShareStanzaItem(
                order: stanzaOrder ?? 1,
                label: stanzaLabel ?? '',
                textPrimary: textPrimary ?? '',
                textSecondary: textSecondary,
              ),
            ];

  /// Single-stanza constructor for explicit single verse usage
  SacredShareCard.single({
    super.key,
    required this.workTitleGu,
    required this.workTitleEn,
    required String stanzaLabel,
    required int stanzaOrder,
    required this.totalStanzas,
    required String textPrimary,
    String? textSecondary,
    required this.workSlug,
    this.format = ShareCardFormat.story,
    this.theme = ShareCardTheme.kesari,
    this.scriptMode = ScriptMode.gu,
  }) : stanzas = [
          ShareStanzaItem(
            order: stanzaOrder,
            label: stanzaLabel,
            textPrimary: textPrimary,
            textSecondary: textSecondary,
          ),
        ];

  int get _totalLines => stanzas.fold<int>(
        0,
        (sum, s) =>
            sum + s.textPrimary.split('\n').where((l) => l.trim().isNotEmpty).length,
      );

  int get _totalChars => stanzas.fold<int>(
        0,
        (sum, s) => sum + s.textPrimary.length,
      );

  double _getPrimaryFontSize(bool isStory) {
    final count = stanzas.length;
    final lines = _totalLines;
    final chars = _totalChars;
    final isDual = scriptMode == ScriptMode.dual &&
        stanzas.any((s) => s.textSecondary != null && s.textSecondary!.trim().isNotEmpty);

    if (isStory) {
      if (isDual) {
        if (count >= 3 || lines > 10 || chars > 350) return 10.5;
        if (count == 2 || lines > 6 || chars > 200) return 12.0;
        if (lines > 4) return 14.0;
        return 16.0;
      }
      if (count >= 4 || lines > 14 || chars > 450) return 10.5;
      if (count == 3 || lines > 10 || chars > 300) return 12.0;
      if (count == 2 || lines > 6 || chars > 180) return 14.0;
      if (lines > 4) return 16.5;
      return 18.5;
    } else {
      // 1:1 square post
      if (isDual) {
        if (count >= 3 || lines > 8 || chars > 250) return 9.0;
        if (count == 2 || lines > 5 || chars > 150) return 10.5;
        return 12.0;
      }
      if (count >= 4 || lines > 12 || chars > 350) return 9.5;
      if (count == 3 || lines > 8 || chars > 240) return 11.0;
      if (count == 2 || lines > 5 || chars > 140) return 13.0;
      return 15.0;
    }
  }

  double _getLineHeight(bool isStory) {
    if (stanzas.length >= 3 || _totalLines > 8) {
      return isStory ? 1.45 : 1.35;
    }
    if (stanzas.length == 2 || _totalLines > 5) {
      return isStory ? 1.55 : 1.45;
    }
    return isStory ? 1.75 : 1.6;
  }

  int? _getMaxLinesPerStanza(bool isStory) {
    if (stanzas.length >= 4) return isStory ? 4 : 3;
    if (stanzas.length == 3) return isStory ? 5 : 4;
    if (stanzas.length == 2) return isStory ? 7 : 5;
    return null;
  }

  String _getStanzaBadgeLabel() {
    if (stanzas.isEmpty) return '';
    if (stanzas.length == 1) {
      return '${stanzas.first.label}  •  ${stanzas.first.order} / $totalStanzas';
    }

    final orders = stanzas.map((s) => s.order).toList()..sort();
    final isConsecutive = orders.last - orders.first == orders.length - 1;
    if (isConsecutive) {
      return '${stanzas.first.label} ${orders.first}–${orders.last}  •  ${stanzas.length} શ્લોક';
    }
    return '${stanzas.first.label} ${orders.join(", ")}  •  ${stanzas.length} શ્લોક';
  }

  @override
  Widget build(BuildContext context) {
    final isStory = format == ShareCardFormat.story;

    return AspectRatio(
      aspectRatio: format.aspectRatio,
      child: Container(
        decoration: BoxDecoration(
          gradient: theme.backgroundGradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1F000000),
              blurRadius: 18,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              // Subtle sacred decorative border
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: theme.borderColor, width: 1.2),
                    ),
                  ),
                ),
              ),

              // Subtle application watermark in bottom corner
              Positioned(
                right: isStory ? 22 : 18,
                bottom: isStory ? 18 : 14,
                child: Opacity(
                  opacity: 0.55,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '🪔',
                        style: TextStyle(fontSize: isStory ? 9.5 : 8.0),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'અન્વય',
                        style: TextStyle(
                          fontSize: isStory ? 10.5 : 9.0,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8,
                          color: theme.secondaryTextColor,
                          fontFamilyFallback: AppTypography.fontFallbacks,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Subtle fallback domain in opposite bottom corner
              Positioned(
                left: isStory ? 22 : 18,
                bottom: isStory ? 18 : 14,
                child: Opacity(
                  opacity: 0.40,
                  child: Text(
                    'anvay.app',
                    style: TextStyle(
                      fontSize: isStory ? 9.5 : 8.0,
                      fontWeight: FontWeight.w400,
                      letterSpacing: 0.5,
                      color: theme.secondaryTextColor,
                      fontFamilyFallback: AppTypography.fontFallbacks,
                    ),
                  ),
                ),
              ),

              // Main Card Content
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isStory ? 26 : 20,
                  vertical: isStory ? 28 : 18,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Top Section: Sacred Work Title & Stanza Info
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          workTitleGu,
                          style: TextStyle(
                            fontSize: isStory ? 20 : 16,
                            fontWeight: FontWeight.bold,
                            color: theme.textColor,
                            height: 1.25,
                            letterSpacing: 0.3,
                            fontFamilyFallback: AppTypography.fontFallbacks,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (workTitleEn.isNotEmpty && workTitleEn != workTitleGu) ...[
                          const SizedBox(height: 2),
                          Text(
                            workTitleEn,
                            style: TextStyle(
                              fontSize: isStory ? 11 : 9,
                              fontWeight: FontWeight.w500,
                              color: theme.secondaryTextColor.withValues(alpha: 0.8),
                              letterSpacing: 0.4,
                              fontFamilyFallback: AppTypography.fontFallbacks,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        SizedBox(height: isStory ? 8 : 5),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2.5),
                          decoration: BoxDecoration(
                            color: theme.accentColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: theme.accentColor.withValues(alpha: 0.3),
                              width: 0.8,
                            ),
                          ),
                          child: Text(
                            _getStanzaBadgeLabel(),
                            style: TextStyle(
                              fontSize: isStory ? 10 : 8.5,
                              fontWeight: FontWeight.w600,
                              color: theme.accentColor,
                              letterSpacing: 0.5,
                              fontFamilyFallback: AppTypography.fontFallbacks,
                            ),
                          ),
                        ),
                      ],
                    ),

                    // Middle Section: Sacred Verse Stanza (Scaled to fit 100% of text without truncation)
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: isStory ? 8 : 4,
                          horizontal: isStory ? 4 : 2,
                        ),
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.center,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: isStory ? 480 : 420,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  for (int i = 0; i < stanzas.length; i++) ...[
                                    if (i > 0) ...[
                                      SizedBox(height: isStory ? (stanzas.length > 2 ? 6 : 10) : 5),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            width: 14,
                                            height: 1,
                                            color: theme.borderColor,
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(horizontal: 6),
                                            child: Text(
                                              '॥ ${stanzas[i].order} ॥',
                                              style: TextStyle(
                                                fontSize: isStory ? 9.5 : 8.0,
                                                fontWeight: FontWeight.w600,
                                                color: theme.accentColor,
                                                fontFamilyFallback: AppTypography.fontFallbacks,
                                              ),
                                            ),
                                          ),
                                          Container(
                                            width: 14,
                                            height: 1,
                                            color: theme.borderColor,
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: isStory ? (stanzas.length > 2 ? 5 : 8) : 4),
                                    ],
                                    Text(
                                      stanzas[i].textPrimary,
                                      style: TextStyle(
                                        fontSize: _getPrimaryFontSize(isStory),
                                        fontWeight: FontWeight.w600,
                                        color: theme.textColor,
                                        height: _getLineHeight(isStory),
                                        letterSpacing: 0.25,
                                        fontFamilyFallback: AppTypography.fontFallbacks,
                                      ),
                                      textAlign: TextAlign.center,
                                      maxLines: _getMaxLinesPerStanza(isStory),
                                      overflow: _getMaxLinesPerStanza(isStory) != null
                                          ? TextOverflow.ellipsis
                                          : TextOverflow.clip,
                                    ),
                                    if (stanzas[i].textSecondary != null &&
                                        stanzas[i].textSecondary!.trim().isNotEmpty &&
                                        scriptMode == ScriptMode.dual) ...[
                                      SizedBox(height: isStory ? 4 : 3),
                                      Text(
                                        stanzas[i].textSecondary!,
                                        style: TextStyle(
                                          fontSize: (_getPrimaryFontSize(isStory) * 0.75).clamp(8.0, 11.5),
                                          fontStyle: FontStyle.italic,
                                          fontWeight: FontWeight.w400,
                                          color: theme.secondaryTextColor,
                                          height: 1.35,
                                          letterSpacing: 0.1,
                                          fontFamilyFallback: AppTypography.fontFallbacks,
                                        ),
                                        textAlign: TextAlign.center,
                                        maxLines: _getMaxLinesPerStanza(isStory) != null
                                            ? (_getMaxLinesPerStanza(isStory)! - 1).clamp(2, 6)
                                            : null,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Bottom Spacing to ensure clean breathing room above corner watermarks
                    SizedBox(height: isStory ? 20 : 14),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
