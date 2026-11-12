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

              // Main Card Content
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isStory ? 28 : 22,
                  vertical: isStory ? 36 : 22,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Top Section: Invocation & Sacred Work Title
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '॥ श्री गणेशाय नमः ॥',
                          style: TextStyle(
                            fontSize: isStory ? 12 : 10,
                            fontWeight: FontWeight.w600,
                            color: theme.accentColor,
                            letterSpacing: 1.5,
                            fontFamilyFallback: AppTypography.fontFallbacks,
                          ),
                        ),
                        SizedBox(height: isStory ? 8 : 4),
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
                        SizedBox(height: isStory ? 10 : 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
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
                              fontSize: isStory ? 10 : 9,
                              fontWeight: FontWeight.w600,
                              color: theme.accentColor,
                              letterSpacing: 0.5,
                              fontFamilyFallback: AppTypography.fontFallbacks,
                            ),
                          ),
                        ),
                      ],
                    ),

                    // Middle Section: Sacred Verse Stanza
                    Expanded(
                      child: Center(
                        child: SingleChildScrollView(
                          physics: const NeverScrollableScrollPhysics(),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                textPrimary,
                                style: TextStyle(
                                  fontSize: isStory ? 17 : 14,
                                  fontWeight: FontWeight.w600,
                                  color: theme.textColor,
                                  height: isStory ? 1.8 : 1.6,
                                  letterSpacing: 0.2,
                                  fontFamilyFallback: AppTypography.fontFallbacks,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              if (textSecondary != null &&
                                  textSecondary!.trim().isNotEmpty &&
                                  scriptMode == ScriptMode.dual) ...[
                                SizedBox(height: isStory ? 14 : 8),
                                Container(
                                  width: 40,
                                  height: 1,
                                  color: theme.borderColor,
                                ),
                                SizedBox(height: isStory ? 12 : 8),
                                Text(
                                  textSecondary!,
                                  style: TextStyle(
                                    fontSize: isStory ? 12 : 10,
                                    fontStyle: FontStyle.italic,
                                    fontWeight: FontWeight.w400,
                                    color: theme.secondaryTextColor,
                                    height: 1.5,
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

                    // Bottom Section: Subtle, Dignified Micro-Signature Watermark
                    // Requirement: "promotion should be subtle not highliting"
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '~ 🪔 ~',
                          style: TextStyle(
                            fontSize: 10,
                            color: theme.accentColor.withValues(alpha: 0.8),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'અન્વય • anvay.app/r/$workSlug/$stanzaOrder',
                          style: TextStyle(
                            fontSize: isStory ? 10 : 8.5,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.4,
                            color: theme.secondaryTextColor.withValues(alpha: 0.75),
                            fontFamilyFallback: AppTypography.fontFallbacks,
                          ),
                        ),
                      ],
                    ),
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
