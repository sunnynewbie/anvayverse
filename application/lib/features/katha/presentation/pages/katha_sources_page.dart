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
import '../../../../shared/widgets/paper/paper.dart';
import '../../domain/entities/story.dart';
import '../../domain/usecases/get_katha_story_usecase.dart';
import '../widgets/katha_app_bar.dart';

class KathaSourcesPage extends StatelessWidget {
  final String storyId;

  const KathaSourcesPage({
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
              title: activeLanguage == 'gu' ? 'સંદર્ભ અને સ્રોત' : 'Sources & Retelling',
              onBack: () => _handleBack(context),
            ),
            body: const Center(
              child: Text('Story sources unavailable'),
            ),
          );
        }

        final story = storyResult.dataOrNull!;
        final sources = story.sources;

    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBack(context);
      },
      child: Scaffold(
        backgroundColor: AppColors.pearlSurface,
        appBar: KathaAppBar(
          title: activeLanguage == 'gu' ? 'સંદર્ભ અને સ્રોત' : 'Sources & Retelling',
          subtitle: story.getTitle(activeLanguage),
          onBack: () => _handleBack(context),
        ),
        body: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            // 1. ABOUT THIS RETELLING EDITORIAL DISCLOSURE
            Container(
              padding: const EdgeInsets.all(16),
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
                      const Icon(Icons.verified_outlined, color: AppColors.onlineSuccess, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        activeLanguage == 'gu' ? 'પ્રમાણિકતા અને સંકલન નીતિ' : 'Editorial Intent & Fidelity',
                        style: AppTypography.cardTitle.copyWith(color: AppColors.saffronDark),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    story.getRetellingNote(activeLanguage),
                    style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.saffronLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      activeLanguage == 'gu'
                          ? '• આ કથા મૂળ શાસ્ત્રીય પાઠનું સરળીકરણ છે, અક્ષરશઃ અનુવાદ નથી.\n• ઘટનાક્રમ, પાત્રો અને ભાવના અક્ષુણ્ણ રાખવામાં આવી છે.\n• કોઈ પણ કાલ્પનિક પ્રસંગો ઉમેરવામાં આવ્યા નથી.'
                          : '• This retelling simplifies classical phrasing without altering events.\n• Character actions, outcomes, and chronological fidelity are strictly maintained.\n• No invented motivations or fictionalized additions.',
                      style: const TextStyle(fontSize: 11, height: 1.4, color: AppColors.saffronDark),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 2. PRIMARY AUTHENTIC SOURCES LIST
            Text(
              activeLanguage == 'gu' ? 'મૂળ સ્રોતો (Primary Sources)' : 'Primary Sources',
              style: AppTypography.sectionHeader.copyWith(fontSize: 15),
            ),
            const SizedBox(height: 12),

            ...sources.map((src) {
              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.cardSurface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      src.workTitle,
                      style: AppTypography.cardTitle.copyWith(fontSize: 14, color: AppColors.templeMaroon),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'પરંપરા: ${src.traditionOrVersion}',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.saffron),
                    ),
                    const Divider(height: 16, color: AppColors.border),
                    if (src.edition != null) ...[
                      _buildMetaRow('આવૃત્તિ (Edition)', src.edition!),
                    ],
                    if (src.translator != null) ...[
                      _buildMetaRow('અનુવાદ / સંસ્કરણ', src.translator!),
                    ],
                    if (src.publisherOrRepository != null) ...[
                      _buildMetaRow('પ્રકાશન / ભંડાર', src.publisherOrRepository!),
                    ],
                    if (src.passageReference != null) ...[
                      _buildMetaRow('સંદર્ભ અધ્યાય/સર્ગ', src.passageReference!),
                    ],
                    if (src.relevanceNote != null) ...[
                      _buildMetaRow('નોંધ', src.relevanceNote!),
                    ],
                    _buildMetaRow(
                      'લાઇસન્સ / અધિકાર',
                      src.publicDomainStatus ? 'Public Domain (સાર્વજનિક સંપત્તિ)' : (src.licenceName ?? 'Licensed'),
                    ),
                  ],
                ),
              );
            }),
            OutlinePillButton(
              label: AppLocalizations.of(context).kathaReaderReportIssue,
              color: AppColors.saffron,
              onPressed: () => context.push('/katha/report?storyId=${story.id}'),
            ),
          ],
        ),
      ),
    );
  },
);
}

  Widget _buildMetaRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textMuted),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
