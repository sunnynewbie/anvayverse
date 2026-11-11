import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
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
    final blocks = segment.getBlocksForLanguage(activeLanguage);

    // Resolve best visual asset for this segment: scene illustration or story cover
    KathaContentBlock? illustrationBlock;
    for (final b in blocks) {
      if (b.type == ContentBlockType.illustration) {
        illustrationBlock = b;
        break;
      }
    }

    final bgAssetUrl = illustrationBlock?.fullWebp ??
        illustrationBlock?.assetUrl ??
        story.images?['fullWebp'] as String? ??
        story.coverAssetUrl;
    final bgImages = illustrationBlock?.images ?? story.images;

    final segmentTitle = segment.getTitle(activeLanguage) ?? story.getTitle(activeLanguage);

    return Container(
      color: const Color(0xFF0C0907),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // 1. ATMOSPHERIC AMBIENT BLURRED BACKDROP (Adapts to scene colors)
          Positioned.fill(
            child: KathaProgressiveImage(
              assetUrl: bgAssetUrl,
              images: bgImages,
              version: story.contentVersion,
              altText: segmentTitle,
              aspectRatio: null,
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.28),
                      Colors.black.withValues(alpha: 0.45),
                      const Color(0xD90C0907),
                    ],
                    stops: const [0.0, 0.45, 1.0],
                  ),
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
                  // Top Status & Navigation Bar
                  Padding(
                    padding: const EdgeInsets.only(top: 4, bottom: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Close / Back button
                        _buildGlassCircleButton(
                          icon: Icons.close_rounded,
                          semanticLabel: 'બંધ કરો, Close reader',
                          onTap: onClose,
                        ),

                        // Center Story Title Pill (Stories / Reels Style)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.saffron.withValues(alpha: 0.4),
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.saffron.withValues(alpha: 0.2),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                          child: Text(
                            story.getTitle(activeLanguage),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFFFDE68A),
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),

                        // Sources Info Button
                        _buildGlassCircleButton(
                          icon: Icons.info_outline_rounded,
                          semanticLabel: 'સ્રોત માહિતી, Sources',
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
                        // Frosted Glass Narrative Card
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                              child: Container(
                                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                                decoration: BoxDecoration(
                                  color: const Color(0xE618120E),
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
                                    // Scrollable Narrative & Dialogue Content
                                    Flexible(
                                      child: SingleChildScrollView(
                                        physics: const BouncingScrollPhysics(),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            ...blocks
                                                .where((b) => b.type != ContentBlockType.illustration)
                                                .map((b) {
                                              if (b.type == ContentBlockType.quote) {
                                                // Sanskrit Verse / Moral Quote Highlight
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
                                              activeLanguage == 'gu'
                                                  ? 'આગળ વાંચવા ઉપર સ્વાઇપ કરો'
                                                  : activeLanguage == 'hi'
                                                      ? 'आगे पढ़ने के लिए ऊपर स्वाइप करें'
                                                      : 'Swipe up to continue',
                                              style: TextStyle(
                                                color: AppColors.saffron.withValues(alpha: 0.9),
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            const Icon(
                                              Icons.keyboard_arrow_down_rounded,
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
                                label: activeLanguage == 'gu' ? 'સાચવો' : 'Save',
                                isActive: isBookmarked,
                                activeColor: AppColors.saffron,
                                semanticLabel: isBookmarked ? 'બુકમાર્ક હટાવો' : 'બુકમાર્ક કરો',
                                onTap: onToggleBookmark,
                              ),
                              const SizedBox(height: 12),

                              // Share Button
                              _buildRailAction(
                                icon: Icons.send_rounded,
                                label: activeLanguage == 'gu' ? 'શેર' : 'Share',
                                semanticLabel: 'કથા શેર કરો, Share story',
                                onTap: onShareStory,
                              ),
                              const SizedBox(height: 12),

                              // Font Size Button
                              _buildRailAction(
                                icon: Icons.text_fields_rounded,
                                label: '${fontSize.toInt()}pt',
                                semanticLabel: 'ફોન્ટ કદ બદલો, Adjust font size',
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
                                label: activeLanguage == 'gu' ? 'ભૂલ' : 'Report',
                                iconSize: 17,
                                semanticLabel: 'ભૂલ જણાવો, Report issue',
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
        return 'हिં';
      default:
        return 'EN';
    }
  }
}
