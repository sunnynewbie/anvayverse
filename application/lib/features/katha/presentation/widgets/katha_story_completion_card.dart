import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../domain/entities/story.dart';
import 'katha_progressive_image.dart';

class KathaStoryCompletionCard extends StatelessWidget {
  final KathaStory story;
  final String activeLanguage;
  final int totalSegments;
  final VoidCallback onReadAgain;
  final VoidCallback onReturnToUniverse;
  final VoidCallback onShareStory;
  final VoidCallback onClose;

  const KathaStoryCompletionCard({
    super.key,
    required this.story,
    required this.activeLanguage,
    required this.totalSegments,
    required this.onReadAgain,
    required this.onReturnToUniverse,
    required this.onShareStory,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final title = story.getTitle(activeLanguage);
    final note = story.getRetellingNote(activeLanguage);

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF26140B),
            Color(0xFF140D09),
            Color(0xFF0A0705),
          ],
        ),
      ),
      child: SafeArea(
        child: Stack(
          children: [
            // Top Close Button
            Positioned(
              top: 8,
              right: 14,
              child: Semantics(
                label: 'બંધ કરો, Close completion',
                button: true,
                child: GestureDetector(
                  onTap: onClose,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.4),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
                    ),
                    child: const Icon(Icons.close_rounded, color: Colors.white, size: 18),
                  ),
                ),
              ),
            ),

            // Main Celebration Content
            Center(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // 1. Glowing Sacred Accomplishment Emblem
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        // Ambient radial glow
                        Container(
                          width: 140,
                          height: 140,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.saffron.withValues(alpha: 0.35),
                                blurRadius: 40,
                                spreadRadius: 10,
                              ),
                            ],
                          ),
                        ),
                        // Golden ring
                        Container(
                          width: 120,
                          height: 120,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFFFBBF24),
                              width: 3,
                            ),
                            gradient: const LinearGradient(
                              colors: [Color(0xFFF59E0B), Color(0xFFEA580C)],
                            ),
                          ),
                          child: ClipOval(
                            child: KathaProgressiveImage(
                              assetUrl: story.coverAssetUrl,
                              images: story.images,
                              altText: title,
                              aspectRatio: 1.0,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        // Achievement Badge Pin
                        Positioned(
                          bottom: 0,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFEA580C), Color(0xFFD97706)],
                              ),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFFEF3C7), width: 1.2),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black45,
                                  blurRadius: 6,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('✨ ', style: TextStyle(fontSize: 10)),
                                Text(
                                  'સંપૂર્ણ • Completed',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),

                    // 2. Celebratory Headline & Title
                    Text(
                      activeLanguage == 'gu'
                          ? 'ગાથા પરિપૂર્ણ!'
                          : activeLanguage == 'hi'
                              ? 'गाथा संपूर्ण!'
                              : 'Wisdom Unlocked!',
                      style: AppTypography.heroTitle.copyWith(
                        color: const Color(0xFFFDE68A),
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      title,
                      style: AppTypography.cardTitle.copyWith(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (note.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(
                        note,
                        style: const TextStyle(
                          color: Color(0xFFD1D5DB),
                          fontSize: 12,
                          height: 1.45,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 20),

                    // 3. Accomplishment Metric Chips
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildMetricChip(
                          icon: Icons.auto_stories_rounded,
                          label: activeLanguage == 'gu'
                              ? 'કથા પરિપૂર્ણ'
                              : activeLanguage == 'hi'
                                  ? 'गाथा संपूर्ण'
                                  : 'Story Completed',
                          color: const Color(0xFFF59E0B),
                        ),
                        _buildMetricChip(
                          icon: Icons.verified_rounded,
                          label: activeLanguage == 'gu' ? 'પ્રમાણિત સ્રોત' : 'Verified Lore',
                          color: const Color(0xFF10B981),
                        ),
                        _buildMetricChip(
                          icon: Icons.workspace_premium_rounded,
                          label: activeLanguage == 'gu' ? 'જ્ઞાન પ્રાપ્ત' : 'Lore Unlocked',
                          color: const Color(0xFFEC4899),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),

                    // 4. Action Suite
                    // Primary: Share on Instagram / WhatsApp Story
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.saffron,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 6,
                          shadowColor: AppColors.saffron.withValues(alpha: 0.5),
                        ),
                        icon: const Icon(Icons.share_rounded, size: 20),
                        label: Text(
                          activeLanguage == 'gu'
                              ? 'ઇન્સ્ટા / વોટ્સએપ પર શેર કરો'
                              : 'Share Story Card',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.3,
                          ),
                        ),
                        onPressed: onShareStory,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Secondary Grid: Read Again & Return to Universe
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: const Icon(Icons.replay_rounded, size: 18),
                            label: Text(
                              activeLanguage == 'gu' ? 'ફરી વાંચો' : 'Read Again',
                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                            ),
                            onPressed: onReadAgain,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFFFBBF24),
                              side: const BorderSide(color: Color(0xFFF59E0B)),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: const Icon(Icons.temple_hindu_rounded, size: 18),
                            label: Text(
                              activeLanguage == 'gu' ? 'સમગ્ર સંગ્રહ' : 'All Stories',
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                            ),
                            onPressed: onReturnToUniverse,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricChip({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
