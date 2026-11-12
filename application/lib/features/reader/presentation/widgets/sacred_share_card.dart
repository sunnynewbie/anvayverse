import 'package:flutter/material.dart';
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

/// Common Visual Devotional Card for Shlok, Aarti, Chalisa, Stotra
/// Excludes Katha as Katha has custom illustrated panels.
class SacredShareCard extends StatelessWidget {
  final String workTitleGu;
  final String workTitleEn;
  final String stanzaLabel;
  final int stanzaOrder;
  final int totalStanzas;
  final String textPrimary;
  final String? textSecondary;
  final String workSlug;
  final ShareCardFormat format;
  final ShareCardTheme theme;
  final ScriptMode scriptMode;

  const SacredShareCard({
    super.key,
    required this.workTitleGu,
    required this.workTitleEn,
    required this.stanzaLabel,
    required this.stanzaOrder,
    required this.totalStanzas,
    required this.textPrimary,
    this.textSecondary,
    required this.workSlug,
    this.format = ShareCardFormat.story,
    this.theme = ShareCardTheme.kesari,
    this.scriptMode = ScriptMode.gu,
  });

  double _getPrimaryFontSize(bool isStory) {
    final lineCount = textPrimary.split('\n').length;
    final isDual = textSecondary != null &&
        textSecondary!.trim().isNotEmpty &&
        scriptMode == ScriptMode.dual;

    if (isStory) {
      if (isDual) {
        if (lineCount > 6) return 13.5;
        if (lineCount > 4) return 15.0;
        return 16.5;
      }
      if (lineCount > 8) return 14.5;
      if (lineCount > 6) return 16.0;
      if (lineCount > 4) return 17.5;
      return 19.0;
    } else {
      // 1:1 square post
      if (isDual) {
        if (lineCount > 4) return 11.5;
        return 13.0;
      }
      if (lineCount > 8) return 12.0;
      if (lineCount > 6) return 13.5;
      if (lineCount > 4) return 14.5;
      return 16.0;
    }
  }

  double _getLineHeight(bool isStory) {
    final lineCount = textPrimary.split('\n').length;
    if (lineCount > 6) return isStory ? 1.55 : 1.45;
    return isStory ? 1.75 : 1.6;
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
                            '$stanzaLabel  •  $stanzaOrder / $totalStanzas',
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
                                  Text(
                                    textPrimary,
                                    style: TextStyle(
                                      fontSize: _getPrimaryFontSize(isStory),
                                      fontWeight: FontWeight.w600,
                                      color: theme.textColor,
                                      height: _getLineHeight(isStory),
                                      letterSpacing: 0.25,
                                      fontFamilyFallback: AppTypography.fontFallbacks,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  if (textSecondary != null &&
                                      textSecondary!.trim().isNotEmpty &&
                                      scriptMode == ScriptMode.dual) ...[
                                    SizedBox(height: isStory ? 12 : 8),
                                    Container(
                                      width: 36,
                                      height: 1,
                                      color: theme.borderColor,
                                    ),
                                    SizedBox(height: isStory ? 10 : 6),
                                    Text(
                                      textSecondary!,
                                      style: TextStyle(
                                        fontSize: isStory ? 12 : 10,
                                        fontStyle: FontStyle.italic,
                                        fontWeight: FontWeight.w400,
                                        color: theme.secondaryTextColor,
                                        height: 1.45,
                                        letterSpacing: 0.1,
                                        fontFamilyFallback: AppTypography.fontFallbacks,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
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
