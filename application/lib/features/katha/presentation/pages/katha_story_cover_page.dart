import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/localization/bloc/locale_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/utils/result.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../domain/entities/story.dart';
import '../../domain/usecases/get_katha_story_usecase.dart';
import '../widgets/katha_app_bar.dart';
import '../widgets/katha_progressive_image.dart';

class KathaStoryCoverPage extends StatelessWidget {
  final String storyId;

  const KathaStoryCoverPage({
    super.key,
    required this.storyId,
  });

  void _handleBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.katha);
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeLanguage = context.watch<LocaleBloc>().state.locale.languageCode;

    return FutureBuilder<Result<KathaStory>>(
      future: sl<GetKathaStoryUseCase>()(storyId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: AppColors.pearlSurface,
            body: Center(child: CircularProgressIndicator(color: AppColors.saffron)),
          );
        }

        final storyResult = snapshot.data;
        if (storyResult == null || storyResult.isFailure) {
          return Scaffold(
            backgroundColor: AppColors.pearlSurface,
            appBar: KathaAppBar(
              title: activeLanguage == 'gu' ? 'કથા' : 'Katha Story',
              onBack: () => _handleBack(context),
            ),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 48, color: AppColors.saffron),
                    const SizedBox(height: 12),
                    Text(
                      storyResult?.failureOrNull?.message ?? (activeLanguage == 'gu' ? 'કથા લોડ કરવામાં નિષ્ફળ' : 'Failed to load story'),
                      style: AppTypography.cardTitle,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.saffron,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => context.pushReplacement('/katha/story/$storyId'),
                      child: Text(activeLanguage == 'gu' ? 'ફરી પ્રયાસ કરો' : 'Retry'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final story = storyResult.dataOrNull!;

        final title = story.getTitle(activeLanguage);
        final intro = story.getIntroduction(activeLanguage);
        final note = story.getRetellingNote(activeLanguage);

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            _handleBack(context);
          },
          child: Scaffold(
            backgroundColor: AppColors.pearlSurface,
            appBar: KathaAppBar(
              title: title,
              onBack: () => _handleBack(context),
              actions: [
                IconButton(
                  icon: const Icon(Icons.source_outlined, color: AppColors.saffron),
                  tooltip: 'સંદર્ભ અને પ્રમાણિકતા, Sources & Retelling',
                  onPressed: () => context.push('/katha/story/${story.id}/sources'),
                ),
              ],
            ),
            body: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Story Hero Art with Progressive LQIP Caching
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: KathaProgressiveImage(
                      assetUrl: story.coverAssetUrl,
                      images: story.images,
                      altText: title,
                      aspectRatio: 16 / 9,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Badges
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.saffronLight,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${story.totalSegments} પ્રસંગો • Episodes',
                          style: AppTypography.cardSubtitle.copyWith(
                            color: AppColors.saffronDark,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.verified, size: 14, color: Colors.green),
                            SizedBox(width: 4),
                            Text(
                              'પ્રમાણિત સ્રોત, Verified',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Title
                  Text(
                    title,
                    style: AppTypography.heroTitle.copyWith(
                      color: AppColors.saffronDark,
                      fontSize: 22,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Introduction
                  Text(
                    intro,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.6,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Retelling Note
                  if (note.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.cardSurface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.info_outline, size: 16, color: AppColors.saffron),
                              SizedBox(width: 6),
                              Text(
                                'પરંપરા અને સંકલન નોંધ, Retelling Approach',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.saffronDark,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            note,
                            style: AppTypography.cardSubtitle.copyWith(
                              fontStyle: FontStyle.italic,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Action Button
                  SizedBox(
                    width: double.infinity,
                    child: AppButton(
                      label: 'વાંચન શરૂ કરો • Begin Reading',
                      icon: const Icon(Icons.play_arrow_rounded),
                      onPressed: () => context.push('/katha/story/${story.id}/read'),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
