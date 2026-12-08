import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../domain/entities/story.dart';
import 'katha_progressive_image.dart';

class KathaStoryCompletionCard extends StatelessWidget {
  final KathaStory story;
  final String activeLanguage;
  final int totalSegments;
  final KathaStory? nextStory;
  final VoidCallback? onNextStory;
  final VoidCallback onReadAgain;
  final VoidCallback onReturnToUniverse;
  final VoidCallback onShareStory;
  final VoidCallback onClose;

  const KathaStoryCompletionCard({
    super.key,
    required this.story,
    required this.activeLanguage,
    required this.totalSegments,
    this.nextStory,
    this.onNextStory,
    required this.onReadAgain,
    required this.onReturnToUniverse,
    required this.onShareStory,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = story.getTitle(activeLanguage);
    final note = story.getRetellingNote(activeLanguage);
    final hasNext = nextStory != null && onNextStory != null;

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
                label: l10n.kathaReaderCloseCompletion,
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
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // 1. Glowing Sacred Accomplishment Emblem
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 124,
                          height: 124,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.saffron.withValues(alpha: 0.35),
                                blurRadius: 36,
                                spreadRadius: 8,
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 108,
                          height: 108,
                          padding: const EdgeInsets.all(3.5),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFFFBBF24),
                              width: 2.5,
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
                            child: Text(
                              '✨ ${l10n.kathaReaderCompleted}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // 2. Celebratory Headline & Title
                    Text(
                      l10n.kathaReaderWisdomUnlocked,
                      style: AppTypography.heroTitle.copyWith(
                        color: const Color(0xFFFDE68A),
                        fontSize: 24,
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
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (note.isNotEmpty) ...[
                      const SizedBox(height: 8),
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
                    const SizedBox(height: 16),

                    // 3. Accomplishment Metric Chips
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildMetricChip(
                          icon: Icons.auto_stories_rounded,
                          label: '$totalSegments ${l10n.kathaReaderScenesRead}',
                          color: const Color(0xFFF59E0B),
                        ),
                        _buildMetricChip(
                          icon: Icons.verified_rounded,
                          label: l10n.kathaVerifiedSource,
                          color: const Color(0xFF10B981),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),

                    // 4. Next Up Preview Banner (when another story exists in this world)
                    if (hasNext) ...[
                      GestureDetector(
                        onTap: onNextStory,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E140E),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: AppColors.saffron.withValues(alpha: 0.45),
                              width: 1.2,
                            ),
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: SizedBox(
                                  width: 68,
                                  height: 48,
                                  child: KathaProgressiveImage(
                                    assetUrl: nextStory!.coverAssetUrl,
                                    images: nextStory!.images,
                                    altText: nextStory!.getTitle(activeLanguage),
                                    aspectRatio: 16 / 9,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.kathaReaderNextUp,
                                      style: const TextStyle(
                                        color: AppColors.saffron,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.8,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      nextStory!.getTitle(activeLanguage),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        height: 1.25,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(
                                Icons.arrow_forward_ios_rounded,
                                color: AppColors.saffron,
                                size: 16,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Primary CTA: Read Next Story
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
                          icon: const Icon(Icons.play_arrow_rounded, size: 22),
                          label: Text(
                            l10n.kathaReaderReadNextStory,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.3,
                            ),
                          ),
                          onPressed: onNextStory,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ] else ...[
                      // Primary CTA when this is the last story in the world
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
                            l10n.kathaReaderShareCard,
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
                    ],

                    // Secondary Row: Read Again, Share (if next exists), All Stories
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: BorderSide(color: Colors.white.withValues(alpha: 0.28)),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: const Icon(Icons.replay_rounded, size: 17),
                            label: Text(
                              l10n.kathaReaderReadAgain,
                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
                            ),
                            onPressed: onReadAgain,
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (hasNext) ...[
                          OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: BorderSide(color: Colors.white.withValues(alpha: 0.28)),
                              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: onShareStory,
                            child: const Icon(Icons.share_rounded, size: 18),
                          ),
                          const SizedBox(width: 8),
                        ],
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
                            icon: const Icon(Icons.temple_hindu_rounded, size: 17),
                            label: Text(
                              l10n.kathaReaderAllStories,
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                            ),
                            onPressed: onReturnToUniverse,
                          ),
                        ),
                      ],
                    ),

                    if (hasNext) ...[
                      const SizedBox(height: 22),
                      GestureDetector(
                        onTap: onNextStory,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.keyboard_arrow_up_rounded,
                              color: AppColors.saffron,
                              size: 18,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              l10n.kathaReaderSwipeForNextStory,
                              style: TextStyle(
                                color: AppColors.saffron.withValues(alpha: 0.9),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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
