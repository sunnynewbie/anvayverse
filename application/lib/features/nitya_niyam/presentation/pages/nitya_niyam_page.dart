import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../../../library/domain/entities/work_entity.dart';
import '../../../library/presentation/bloc/library_bloc.dart';
import '../../../reader/presentation/bloc/reader_bloc.dart';

class NityaNiyamPage extends StatefulWidget {
  const NityaNiyamPage({super.key});

  @override
  State<NityaNiyamPage> createState() => _NityaNiyamPageState();
}

class _NityaNiyamPageState extends State<NityaNiyamPage>
    with AutomaticKeepAliveClientMixin {
  @override
  void initState() {
    super.initState();
    // Load works for nitya niyam if not already loaded
    if (context.read<LibraryBloc>().state is LibraryInitial) {
      context.read<LibraryBloc>().add(const LoadWorksEvent());
    }
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context);

    return RefreshIndicator(
      onRefresh: () async {
        context.read<LibraryBloc>().add(const LoadWorksEvent());
      },
      child: BlocBuilder<LibraryBloc, LibraryState>(
        builder: (context, state) {
          if (state is LibraryLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.saffron),
            );
          }

          final allWorks = state is LibraryLoaded ? state.allWorks : <WorkEntity>[];

          // Filter Morning Routine: samay-prabhat or morning stotras
          final morningWorks = allWorks.where((w) {
            return w.occasionIds.contains('samay-prabhat') ||
                w.formId == 'chalisa' ||
                w.deityId == 'D01' ||
                w.slug.contains('gayatri');
          }).take(4).toList();

          // Filter Evening Routine: samay-sandhya or aartis / ashtaks
          final eveningWorks = allWorks.where((w) {
            return w.occasionIds.contains('samay-sandhya') ||
                w.formId == 'aarti' ||
                w.formId == 'ashtak';
          }).take(4).toList();

          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.nityaNiyamTitle, style: AppTypography.sectionHeader),
                const SizedBox(height: 1),
                Text(
                  l10n.nityaNiyamSubtitle,
                  style: AppTypography.cardSubtitle.copyWith(fontSize: 10),
                ),
                const SizedBox(height: 16),

                // 1. Morning Routine Card
                _buildRoutineCard(
                  context: context,
                  title: l10n.morningRoutineSection,
                  badge: '${morningWorks.length} ${l10n.routinePaath}',
                  works: morningWorks,
                  l10n: l10n,
                ),
                const SizedBox(height: 14),

                // 2. Evening Routine Card
                _buildRoutineCard(
                  context: context,
                  title: l10n.eveningRoutineSection,
                  badge: '${eveningWorks.length} ${l10n.routinePaath}',
                  works: eveningWorks,
                  l10n: l10n,
                ),
                const SizedBox(height: 14),

                // 3. Offline Packs Status Card (Figma 1:1)
                AppContainer.card(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${l10n.offlinePackStatus} (${allWorks.length} ${l10n.deityWorks})',
                            style: AppTypography.cardTitle,
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.successBg,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              l10n.allStored,
                              style: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: AppColors.onlineSuccess,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'તમામ ${allWorks.length} સ્તોત્રો, ચાલીસા અને આરતી ઇન્ટરનેટ વગર સંપૂર્ણપણે ઉપલબ્ધ છે.',
                        style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, height: 1.4),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildRoutineCard({
    required BuildContext context,
    required String title,
    required String badge,
    required List<WorkEntity> works,
    required AppLocalizations l10n,
  }) {
    return AppContainer.card(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: AppTypography.cardTitle),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.saffronLight,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  badge,
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: AppColors.saffron,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (works.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                l10n.noStotra,
                style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
            )
          else
            ...works.asMap().entries.map((entry) {
              final index = entry.key + 1;
              final work = entry.value;
              return _buildRoutineItem(
                context: context,
                order: index,
                work: work,
                l10n: l10n,
              );
            }),
        ],
      ),
    );
  }

  Widget _buildRoutineItem({
    required BuildContext context,
    required int order,
    required WorkEntity work,
    required AppLocalizations l10n,
  }) {
    final localizedTitle = work.title.forLocale(Localizations.localeOf(context).languageCode);
    return Semantics(
      label: '$order. $localizedTitle, ${work.durationMin ?? 5} ${l10n.durationMin}',
      hint: 'વાંચવા માટે ડબલ ટેપ કરો, Double tap to read',
      button: true,
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        decoration: BoxDecoration(
          color: AppColors.cardAlt,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              context.read<ReaderBloc>().add(OpenWorkForReadingEvent(work));
              context.push(AppRoutes.reader);
            },
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        '$order. ',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.saffron,
                        ),
                      ),
                      Text(
                        localizedTitle,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Text(
                        '${work.durationMin ?? 5} ${l10n.minuteShort}',
                        style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right, size: 14, color: AppColors.textMuted),
                    ],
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
