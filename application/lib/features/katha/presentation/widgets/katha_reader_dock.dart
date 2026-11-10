import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/accessible_icon_button.dart';

class KathaReaderDock extends StatelessWidget {
  final double currentFontSize;
  final bool isSegmentBookmarked;
  final String activeLanguage;
  final VoidCallback onDecreaseFont;
  final VoidCallback onIncreaseFont;
  final VoidCallback onToggleBookmark;
  final VoidCallback onShareStory;
  final VoidCallback onReport;
  final ValueChanged<String> onChangeLanguage;

  const KathaReaderDock({
    super.key,
    required this.currentFontSize,
    required this.isSegmentBookmarked,
    required this.activeLanguage,
    required this.onDecreaseFont,
    required this.onIncreaseFont,
    required this.onToggleBookmark,
    required this.onShareStory,
    required this.onReport,
    required this.onChangeLanguage,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.pearlSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border, width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x18000000),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Font Size Stepper
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AccessibleIconButton(
                  icon: const Text('A-', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.saffron)),
                  semanticLabel: 'ફોન્ટનું કદ ઘટાડો, Decrease font size',
                  onTap: onDecreaseFont,
                ),
                Text(
                  '${currentFontSize.toInt()}',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textMuted),
                ),
                AccessibleIconButton(
                  icon: const Text('A+', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.saffron)),
                  semanticLabel: 'ફોન્ટનું કદ વધારો, Increase font size',
                  onTap: onIncreaseFont,
                ),
              ],
            ),

            Container(height: 24, width: 1, color: AppColors.border),

            // Language Selector Popup
            PopupMenuButton<String>(
              initialValue: activeLanguage,
              onSelected: onChangeLanguage,
              tooltip: 'ભાષા બદલો, Change Language',
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'gu', child: Text('ગુજરાતી (Gujarati)')),
                PopupMenuItem(value: 'hi', child: Text('हिन्दी (Hindi)')),
                PopupMenuItem(value: 'en', child: Text('English')),
              ],
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _languageLabel(activeLanguage),
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.saffron),
                    ),
                    const Icon(Icons.arrow_drop_down, size: 16, color: AppColors.saffron),
                  ],
                ),
              ),
            ),

            Container(height: 24, width: 1, color: AppColors.border),

            // Bookmark Segment
            AccessibleIconButton(
              icon: Icon(
                isSegmentBookmarked ? Icons.bookmark : Icons.bookmark_border,
                size: 20,
                color: isSegmentBookmarked ? AppColors.saffron : AppColors.textSecondary,
              ),
              semanticLabel: isSegmentBookmarked
                  ? 'પ્રસંગ બુકમાર્કમાંથી હટાવો, Remove segment bookmark'
                  : 'પ્રસંગ બુકમાર્ક કરો, Bookmark segment',
              onTap: onToggleBookmark,
            ),

            // Share Story
            AccessibleIconButton(
              icon: const Icon(Icons.share_outlined, size: 20, color: AppColors.textSecondary),
              semanticLabel: 'કથા શેર કરો, Share story',
              onTap: onShareStory,
            ),

            // Report Issue
            AccessibleIconButton(
              icon: const Icon(Icons.flag_outlined, size: 20, color: AppColors.textMuted),
              semanticLabel: 'ભૂલ જણાવો, Report issue',
              onTap: onReport,
            ),
          ],
        ),
      ),
    );
  }

  String _languageLabel(String lang) {
    switch (lang) {
      case 'gu':
        return 'ગુજ';
      case 'hi':
        return 'हिं';
      default:
        return 'EN';
    }
  }
}
