import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_typography.dart';
import '../localization/app_localizations.dart';

/// Persistent Floating Bottom Mini Player / Active Chanting Bar (Figma Frame 7:731)
class PersistentMiniPlayer extends StatelessWidget {
  final String titleGu;
  final String titleEng;
  final String snippet;
  final bool isPlaying;
  final VoidCallback onTap;
  final VoidCallback onTogglePlay;

  const PersistentMiniPlayer({
    super.key,
    required this.titleGu,
    required this.titleEng,
    required this.snippet,
    this.isPlaying = true,
    required this.onTap,
    required this.onTogglePlay,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'સક્રિય પાઠ: $titleGu ($titleEng), $snippet',
      hint: 'વાંચન મોડ ખોલવા માટે ડબલ ટેપ કરો, Double tap to open full reader',
      button: true,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.98),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.borderAlt),
          boxShadow: const [
            BoxShadow(
              color: Color(0x18000000),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                children: [
                  // Sacred Diya Icon
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.cardAlt,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    alignment: Alignment.center,
                    child: const Text('🪔', style: TextStyle(fontSize: 18)),
                  ),
                  const SizedBox(width: 10),

                  // Stotra Title & Snippet Preview
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                titleGu,
                                style: AppTypography.cardTitle.copyWith(fontSize: 12),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1.5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.saffronLight,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                AppLocalizations.of(context).pathActive,
                                style: const TextStyle(
                                  fontSize: 8,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.saffron,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 1),
                        Text(
                          snippet,
                          style: AppTypography.cardSubtitle.copyWith(fontSize: 10),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),

                  // Play/Pause Action
                  Semantics(
                    label: isPlaying ? 'પાઠ થોભો, Pause recitation' : 'પાઠ શરૂ કરો, Play recitation',
                    button: true,
                    child: InkWell(
                      onTap: onTogglePlay,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                        alignment: Alignment.center,
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: const BoxDecoration(
                            color: AppColors.saffron,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            isPlaying ? Icons.pause : Icons.play_arrow,
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

