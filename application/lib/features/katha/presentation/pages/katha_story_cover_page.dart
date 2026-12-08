import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/localization/bloc/locale_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/utils/result.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../domain/entities/story.dart';
import '../../domain/usecases/get_katha_story_usecase.dart';
import '../widgets/katha_app_bar.dart';
import '../widgets/katha_progressive_image.dart';

class KathaStoryCoverPage extends StatefulWidget {
  final String storyId;
  final KathaStory? initialStory;

  const KathaStoryCoverPage({
    super.key,
    required this.storyId,
    this.initialStory,
  });

  @override
  State<KathaStoryCoverPage> createState() => _KathaStoryCoverPageState();
}

class _KathaStoryCoverPageState extends State<KathaStoryCoverPage> {
  late Future<Result<KathaStory>> _storyFuture;
  KathaStory? _currentStory;

  @override
  void initState() {
    super.initState();
    _currentStory = widget.initialStory;
    _storyFuture = sl<GetKathaStoryUseCase>()(widget.storyId);
  }

  void _handleBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.katha);
    }
  }

  Widget _buildStoryBody(
    BuildContext context,
    KathaStory story,
    String activeLanguage,
    AppLocalizations l10n,
  ) {
    final title = story.getTitle(activeLanguage);
    final intro = story.getIntroduction(activeLanguage);
    final note = story.getRetellingNote(activeLanguage);

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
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
              version: story.contentVersion,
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
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.verified, size: 14, color: Colors.green),
                    const SizedBox(width: 4),
                    Text(
                      l10n.kathaVerifiedSource,
                      style: const TextStyle(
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
                  Row(
                    children: [
                      const Icon(Icons.info_outline, size: 16, color: AppColors.saffron),
                      const SizedBox(width: 6),
                      Text(
                        l10n.kathaRetellingApproach,
                        style: const TextStyle(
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
              label: l10n.kathaBeginReading,
              icon: const Icon(Icons.play_arrow_rounded),
              onPressed: () => context.push('/katha/story/${story.id}/read'),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final activeLanguage = context.watch<LocaleBloc>().state.locale.languageCode;

    if (_currentStory != null) {
      return PopScope(
        canPop: context.canPop(),
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          _handleBack(context);
        },
        child: Scaffold(
          backgroundColor: AppColors.pearlSurface,
          appBar: KathaAppBar(
            title: _currentStory!.getTitle(activeLanguage),
            onBack: () => _handleBack(context),
            actions: [
              IconButton(
                icon: const Icon(Icons.source_outlined, color: AppColors.saffron),
                tooltip: l10n.kathaSourcesAndFidelity,
                onPressed: () => context.push('/katha/story/${_currentStory!.id}/sources'),
              ),
            ],
          ),
          body: _buildStoryBody(context, _currentStory!, activeLanguage, l10n),
        ),
      );
    }

    return FutureBuilder<Result<KathaStory>>(
      future: _storyFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            backgroundColor: AppColors.pearlSurface,
            appBar: KathaAppBar(
              title: l10n.kathaTitle,
              onBack: () => _handleBack(context),
            ),
            body: const Center(child: CircularProgressIndicator(color: AppColors.saffron)),
          );
        }

        final storyResult = snapshot.data;
        if (storyResult == null || storyResult.isFailure) {
          return Scaffold(
            backgroundColor: AppColors.pearlSurface,
            appBar: KathaAppBar(
              title: l10n.kathaTitle,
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
                      storyResult?.failureOrNull?.message ?? l10n.kathaFailedToLoad,
                      style: AppTypography.cardTitle,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.saffron,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        setState(() {
                          _storyFuture = sl<GetKathaStoryUseCase>()(widget.storyId);
                        });
                      },
                      child: Text(l10n.kathaRetry),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final story = storyResult.dataOrNull!;
        return PopScope(
          canPop: context.canPop(),
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            _handleBack(context);
          },
          child: Scaffold(
            backgroundColor: AppColors.pearlSurface,
            appBar: KathaAppBar(
              title: story.getTitle(activeLanguage),
              onBack: () => _handleBack(context),
              actions: [
                IconButton(
                  icon: const Icon(Icons.source_outlined, color: AppColors.saffron),
                  tooltip: l10n.kathaSourcesAndFidelity,
                  onPressed: () => context.push('/katha/story/${story.id}/sources'),
                ),
              ],
            ),
            body: _buildStoryBody(context, story, activeLanguage, l10n),
          ),
        );
      },
    );
  }
}
