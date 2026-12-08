import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../domain/entities/content_block.dart';
import '../../domain/entities/segment.dart';
import '../../domain/entities/story.dart';
import 'katha_progressive_image.dart';

class KathaReelSegmentCard extends StatelessWidget {
  final KathaStory story;
  final KathaSegment segment;
  final int segmentIndex;
  final int totalSegments;
  final String activeLanguage;
  final double fontSize;
  final bool isBookmarked;
  final VoidCallback onToggleBookmark;
  final VoidCallback onShareStory;
  final void Function(double delta) onStepFontSize;
  final void Function(String languageCode) onChangeLanguage;
  final VoidCallback onOpenSources;
  final VoidCallback onOpenReport;
  final VoidCallback onClose;
  final VoidCallback? onNextSegment;

  const KathaReelSegmentCard({
    super.key,
    required this.story,
    required this.segment,
    required this.segmentIndex,
    required this.totalSegments,
    required this.activeLanguage,
    required this.fontSize,
    required this.isBookmarked,
    required this.onToggleBookmark,
    required this.onShareStory,
    required this.onStepFontSize,
    required this.onChangeLanguage,
    required this.onOpenSources,
    required this.onOpenReport,
    required this.onClose,
    this.onNextSegment,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final blocks = segment.getBlocksForLanguage(activeLanguage);

    // Resolve best visual asset for this segment: scene illustration or story cover
    KathaContentBlock? illustrationBlock;
    for (final b in blocks) {
      if (b.type == ContentBlockType.illustration) {
        illustrationBlock = b;
        break;
      }
    }

    // Fallback: search across all localized blocks in the segment if illustration block is omitted in active language
    if (illustrationBlock == null) {
      for (final list in segment.localizedBlocks.values) {
        for (final b in list) {
          if (b.type == ContentBlockType.illustration) {
            illustrationBlock = b;
            break;
          }
        }
        if (illustrationBlock != null) break;
      }
    }

    final bgAssetUrl = illustrationBlock?.fullWebp ??
        illustrationBlock?.assetUrl ??
        story.images?['fullWebp'] as String? ??
        story.coverAssetUrl;
    final bgImages = illustrationBlock?.images ?? story.images;

    final storyTitle = story.getTitle(activeLanguage);
    final rawSegmentTitle = segment.getTitle(activeLanguage);
    final segmentTitle = (rawSegmentTitle != null && rawSegmentTitle.trim().isNotEmpty)
        ? rawSegmentTitle.trim()
        : storyTitle;

    return Container(
      color: const Color(0xFF0C0907),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // 1. LIGHTWEIGHT ATMOSPHERIC SCRIM (Smooth 120fps swiping)
          Positioned.fill(
            child: Opacity(
              opacity: 0.24,
              child: KathaProgressiveImage(
                assetUrl: bgAssetUrl,
                images: bgImages,
                version: story.contentVersion,
                altText: segmentTitle,
                aspectRatio: null,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xCC0C0907),
                    const Color(0x99120D0A),
                    const Color(0xF50C0907),
                  ],
                  stops: const [0.0, 0.42, 1.0],
                ),
              ),
            ),
          ),

          // 2. MAIN REEL VIEWPORT CONTENT
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                children: [
                  // Top Reels-style Segmented Progress Bar
                  if (totalSegments > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 6, bottom: 6),
                      child: Row(
                        children: List.generate(totalSegments, (i) {
                          final isCompleted = i <= segmentIndex;
                          return Expanded(
                            child: Container(
                              height: 3,
                              margin: EdgeInsets.only(right: i == totalSegments - 1 ? 0 : 4),
                              decoration: BoxDecoration(
                                color: isCompleted
                                    ? AppColors.saffron
                                    : Colors.white.withValues(alpha: 0.22),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),

                  // Top Status & Navigation Bar
                  Padding(
                    padding: const EdgeInsets.only(top: 2, bottom: 8),
                    child: Row(
                      children: [
                        // Close / Back button
                        _buildGlassCircleButton(
                          icon: Icons.close_rounded,
                          semanticLabel: l10n.kathaReaderClose,
                          onTap: onClose,
                        ),

                        // Center Story Title Pill (Expanded to prevent RenderFlex overflow)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.6),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: AppColors.saffron.withValues(alpha: 0.4),
                                    width: 1,
                                  ),
                                ),
                                child: Text(
                                  storyTitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Color(0xFFFDE68A),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                        // Sources Info Button
                        _buildGlassCircleButton(
                          icon: Icons.info_outline_rounded,
                          semanticLabel: l10n.kathaSourcesAndFidelity,
                          onTap: onOpenSources,
                        ),
                      ],
                    ),
                  ),

                  // 3. FULL 16:9 HORIZONTAL ARTWORK CARD (Zero Cropping!)
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.saffron.withValues(alpha: 0.35),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.65),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(19),
                      child: AspectRatio(
                        aspectRatio: 16 / 9,
                        child: KathaProgressiveImage(
                          assetUrl: bgAssetUrl,
                          images: bgImages,
                          version: story.contentVersion,
                          altText: segmentTitle,
                          aspectRatio: 16 / 9,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // 4. LOWER SECTION: NARRATIVE CARD + RIGHT FLOATING SOCIAL RAIL
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        // Clean Translucent Narrative Card
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                            decoration: BoxDecoration(
                              color: const Color(0xEB18120E),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: AppColors.saffron.withValues(alpha: 0.25),
                                width: 1,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x66000000),
                                  blurRadius: 20,
                                  offset: Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Scene Eyebrow + Segment Title
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.saffron.withValues(alpha: 0.18),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        '${segmentIndex + 1}/$totalSegments',
                                        style: const TextStyle(
                                          color: AppColors.saffron,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    if (segmentTitle != storyTitle) ...[
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          segmentTitle,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Color(0xFFFDE68A),
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 10),

                                // Scrollable Narrative & Dialogue Content
                                Flexible(
                                  child: SingleChildScrollView(
                                    physics: const ClampingScrollPhysics(),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        ...blocks
                                            .where((b) => b.type != ContentBlockType.illustration)
                                            .map((b) {
                                          if (b.type == ContentBlockType.quote) {
                                            return Container(
                                              margin: const EdgeInsets.symmetric(vertical: 6),
                                              padding: const EdgeInsets.all(10),
                                              decoration: BoxDecoration(
                                                color: const Color(0x4D451A03),
                                                borderRadius: BorderRadius.circular(12),
                                                border: Border.all(color: const Color(0x66F59E0B)),
                                              ),
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    b.text ?? '',
                                                    style: TextStyle(
                                                      color: const Color(0xFFFEF3C7),
                                                      fontSize: fontSize - 1,
                                                      fontStyle: FontStyle.italic,
                                                      fontWeight: FontWeight.w600,
                                                      height: 1.45,
                                                    ),
                                                  ),
                                                  if (b.attribution != null) ...[
                                                    const SizedBox(height: 4),
                                                    Text(
                                                      '— ${b.attribution}',
                                                      style: const TextStyle(
                                                        color: Color(0xFFFDE68A),
                                                        fontSize: 10,
                                                        fontWeight: FontWeight.w700,
                                                      ),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            );
                                          }

                                          return Padding(
                                            padding: const EdgeInsets.only(bottom: 6),
                                            child: Text(
                                              b.text ?? '',
                                              style: TextStyle(
                                                color: const Color(0xFFE5E7EB),
                                                fontSize: fontSize,
                                                height: 1.55,
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ),
                                          );
                                        }),
                                      ],
                                    ),
                                  ),
                                ),

                                // Swipe Hint for Next Scene
                                if (onNextSegment != null) ...[
                                  const SizedBox(height: 8),
                                  GestureDetector(
                                    onTap: onNextSegment,
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          l10n.kathaReaderSwipeToContinue,
                                          style: TextStyle(
                                            color: AppColors.saffron.withValues(alpha: 0.9),
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const Icon(
                                          Icons.keyboard_arrow_up_rounded,
                                          color: AppColors.saffron,
                                          size: 18,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(width: 8),

                        // Floating Social Rail
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Bookmark Button
                              _buildRailAction(
                                icon: isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                                label: isBookmarked ? l10n.kathaReaderSavedScene : l10n.kathaReaderSaveScene,
                                isActive: isBookmarked,
                                activeColor: AppColors.saffron,
                                semanticLabel: isBookmarked
                                    ? l10n.kathaReaderRemoveBookmark
                                    : l10n.kathaReaderBookmarkScene,
                                onTap: onToggleBookmark,
                              ),
                              const SizedBox(height: 12),

                              // Share Button
                              _buildRailAction(
                                icon: Icons.send_rounded,
                                label: l10n.kathaReaderShare,
                                semanticLabel: l10n.kathaReaderShare,
                                onTap: onShareStory,
                              ),
                              const SizedBox(height: 12),

                              // Font Size Button
                              _buildRailAction(
                                icon: Icons.text_fields_rounded,
                                label: '${fontSize.toInt()}pt',
                                semanticLabel: l10n.kathaReaderAdjustFont,
                                onTap: () {
                                  final nextDelta = fontSize >= 24 ? -6.0 : 2.0;
                                  onStepFontSize(nextDelta);
                                },
                              ),
                              const SizedBox(height: 12),

                              // Language Quick Toggle
                              PopupMenuButton<String>(
                                initialValue: activeLanguage,
                                onSelected: onChangeLanguage,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                color: const Color(0xFF1E1712),
                                itemBuilder: (context) => const [
                                  PopupMenuItem(value: 'gu', child: Text('ગુજરાતી (GU)', style: TextStyle(color: Colors.white, fontSize: 13))),
                                  PopupMenuItem(value: 'hi', child: Text('हिन्दी (HI)', style: TextStyle(color: Colors.white, fontSize: 13))),
                                  PopupMenuItem(value: 'en', child: Text('English (EN)', style: TextStyle(color: Colors.white, fontSize: 13))),
                                ],
                                child: Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: const Color(0xCC18120D),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: AppColors.saffron.withValues(alpha: 0.5), width: 1.2),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.4),
                                        blurRadius: 8,
                                      ),
                                    ],
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    _langLabel(activeLanguage),
                                    style: const TextStyle(
                                      color: AppColors.saffron,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),

                              // Report Issue Button
                              _buildRailAction(
                                icon: Icons.flag_outlined,
                                label: l10n.kathaReaderReport,
                                iconSize: 17,
                                semanticLabel: l10n.kathaReaderReportIssue,
                                onTap: onOpenReport,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlassCircleButton({
    required IconData icon,
    required String semanticLabel,
    required VoidCallback onTap,
  }) {
    return Semantics(
      label: semanticLabel,
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.45),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
          ),
          child: Icon(icon, color: Colors.white, size: 18),
        ),
      ),
    );
  }

  Widget _buildRailAction({
    required IconData icon,
    required String label,
    required String semanticLabel,
    required VoidCallback onTap,
    bool isActive = false,
    Color? activeColor,
    double iconSize = 20,
  }) {
    return Semantics(
      label: semanticLabel,
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: isActive
                    ? (activeColor ?? AppColors.saffron).withValues(alpha: 0.25)
                    : const Color(0xCC18120D),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isActive
                      ? (activeColor ?? AppColors.saffron)
                      : Colors.white.withValues(alpha: 0.15),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isActive
                        ? (activeColor ?? AppColors.saffron).withValues(alpha: 0.4)
                        : Colors.black.withValues(alpha: 0.4),
                    blurRadius: isActive ? 12 : 8,
                  ),
                ],
              ),
              child: Icon(
                icon,
                color: isActive ? (activeColor ?? AppColors.saffron) : Colors.white,
                size: iconSize,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                color: isActive ? (activeColor ?? AppColors.saffron) : const Color(0xFFD1D5DB),
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _langLabel(String code) {
    switch (code) {
      case 'gu':
        return 'ગુજ';
      case 'hi':
        return 'હિં';
      default:
        return 'EN';
    }
  }
}
