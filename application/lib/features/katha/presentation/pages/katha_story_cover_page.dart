import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/localization/bloc/locale_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../data/datasources/katha_mock_data.dart';
import '../widgets/katha_app_bar.dart';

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
    final story = KathaMockData.stories.firstWhere(
      (s) => s.id == storyId,
      orElse: () => KathaMockData.stories.first,
    );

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
              // Story Hero Art
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  height: 220,
                  width: double.infinity,
                  decoration: const BoxDecoration(color: AppColors.cardAlt),
                  child: Image.asset(
                    story.coverAssetUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => const Center(
                      child: Icon(Icons.auto_stories, size: 64, color: AppColors.saffron),
                    ),
                  ),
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
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${story.totalSegments} પ્રસંગો • Continuous Feed',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.saffron,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.successBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'પ્રમાણિત સ્રોત • Authentic Sources',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppColors.onlineSuccess,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Title
              Text(title, style: AppTypography.heroTitle.copyWith(fontSize: 22)),
              const SizedBox(height: 10),

              // Introduction
              Text(
                intro,
                style: AppTypography.cardSubtitle.copyWith(
                  fontSize: 14,
                  height: 1.6,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 20),

              // Retelling Note Card
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.cardSurface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.info_outline, size: 16, color: AppColors.saffron),
                        const SizedBox(width: 6),
                        Text(
                          activeLanguage == 'gu' ? 'કથા સંકલન નોંધ' : 'About This Retelling',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.saffron),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      note,
                      style: const TextStyle(fontSize: 12, height: 1.4, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () => context.push('/katha/story/${story.id}/sources'),
                      child: Text(
                        activeLanguage == 'gu' ? 'મૂળ સ્રોતો અને ગ્રંથો જુઓ →' : 'View original sources →',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.saffronDark,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Start Reading CTA
              SizedBox(
                width: double.infinity,
                height: 50,
                child: AppButton.primary(
                  label: activeLanguage == 'gu' ? 'વાચન શરૂ કરો (Start Reading)' : 'Start Reading',
                  icon: const Icon(Icons.menu_book, color: Colors.white, size: 20),
                  semanticLabel: '$title કથા વાંચન શરૂ કરો, Start reading $title',
                  onPressed: () {
                    context.push('/katha/story/${story.id}/read');
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
