import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/filter_pill_bar.dart';
import '../../../library/presentation/bloc/library_bloc.dart';
import '../../../navigation/presentation/bloc/navigation_bloc.dart';
import '../bloc/deity_bloc.dart';

class DeityExplorerPage extends StatefulWidget {
  const DeityExplorerPage({super.key});

  @override
  State<DeityExplorerPage> createState() => _DeityExplorerPageState();
}

class _DeityExplorerPageState extends State<DeityExplorerPage>
    with AutomaticKeepAliveClientMixin {
  @override
  void initState() {
    super.initState();
    // Load deities on page visit if not already loaded
    if (context.read<DeityBloc>().state is DeityInitial) {
      context.read<DeityBloc>().add(const LoadDeitiesEvent());
    }
  }

  @override
  bool get wantKeepAlive => true;

  List<FilterPillItem> _buildFamilyPills(
    BuildContext context,
    DeityLoaded state,
    AppLocalizations l10n,
  ) {
    final counts = state.familyCounts;
    final pills = [
      FilterPillItem(id: 'all', label: '${l10n.viewAll} (${counts['all'] ?? 0})'),
      FilterPillItem(id: 'shaiva', label: '${l10n.familyShaiva} (${counts['shaiva'] ?? 0})'),
      FilterPillItem(id: 'vaishnava', label: '${l10n.familyVaishnava} (${counts['vaishnava'] ?? 0})'),
      FilterPillItem(id: 'shakta', label: '${l10n.familyShakta} (${counts['shakta'] ?? 0})'),
      FilterPillItem(id: 'navgrah', label: '${l10n.familyNavgrah} (${counts['navgrah'] ?? 0})'),
    ];
    if ((counts['other'] ?? 0) > 0) {
      pills.add(FilterPillItem(id: 'other', label: '${l10n.familyOther} (${counts['other']})'));
    }
    return pills;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context);

    return RefreshIndicator(
      onRefresh: () async {
        context.read<DeityBloc>().add(const LoadDeitiesEvent());
      },
      child: BlocBuilder<DeityBloc, DeityState>(
        builder: (context, state) {
          if (state is DeityLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.saffron),
            );
          }

          if (state is DeityError) {
            final msg = state.message == 'loadError' ||
                    state.message == 'Failed to load deities'
                ? l10n.loadError
                : state.message;
            return Center(child: Text(msg));
          }

          if (state is DeityLoaded) {
            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.deitySectionHeader,
                              style: AppTypography.sectionHeader,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 1),
                            Text(
                              l10n.deitySectionSubtitle,
                              style: AppTypography.cardSubtitle.copyWith(fontSize: 10),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.saffronLight,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.saffron.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Text(
                          '${state.allDeities.length} ${l10n.totalDeities}',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: AppColors.saffron,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Family Filter Pills (Dynamically derived from live API data)
                  FilterPillBar(
                    items: _buildFamilyPills(context, state, l10n),
                    selectedId: state.selectedFamily,
                    onSelected: (fam) {
                      context.read<DeityBloc>().add(FilterDeityFamilyEvent(fam));
                    },
                  ),
                  const SizedBox(height: 14),

                  // Deities List Grid
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: state.displayedDeities.length,
                    itemBuilder: (context, index) {
                      final deity = state.displayedDeities[index];
                      final deityName = deity.nameForLocale(
                        Localizations.localeOf(context).languageCode,
                      );
                      return Semantics(
                        label: '$deityName, ${deity.gujlish}',
                        hint: AppLocalizations.of(context).viewDeityWorksHint,
                        button: true,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: AppColors.cardSurface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: deity.isNew ? AppColors.saffron : AppColors.border,
                              width: deity.isNew ? 1.5 : 1,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x06000000),
                                blurRadius: 4,
                                offset: Offset(0, 1),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () {
                                context.read<LibraryBloc>().add(
                                      FilterByDeityEvent(deity.id),
                                    );
                                context.read<NavigationBloc>().add(
                                      const ChangeTabEvent(AppTab.library),
                                    );
                                context.go('${AppRoutes.library}?deity=${deity.id}');
                              },
                              borderRadius: BorderRadius.circular(16),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color: AppColors.cardAlt,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(color: AppColors.border),
                                      ),
                                      alignment: Alignment.center,
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(14),
                                        child: (deity.avatarUrl != null && deity.avatarUrl!.isNotEmpty)
                                            ? Image.asset(
                                                deity.avatarUrl!,
                                                width: 44,
                                                height: 44,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, _, _) => Center(
                                                  child: Text(
                                                    deity.icon,
                                                    style: const TextStyle(fontSize: 22),
                                                  ),
                                                ),
                                              )
                                            : Center(
                                                child: Text(
                                                  deity.icon,
                                                  style: const TextStyle(fontSize: 22),
                                                ),
                                              ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Text(
                                                deityName,
                                                style: AppTypography.cardTitle,
                                              ),
                                              if (deity.isNew) ...[
                                                const SizedBox(width: 6),
                                                Container(
                                                  padding: const EdgeInsets.symmetric(
                                                    horizontal: 5,
                                                    vertical: 1,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: AppColors.saffron,
                                                    borderRadius: BorderRadius.circular(4),
                                                  ),
                                                  child: Text(
                                                    l10n.newDeity,
                                                    style: const TextStyle(
                                                      fontSize: 8,
                                                      fontWeight: FontWeight.bold,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${deity.gujlish} • ${l10n.familyName(deity.family)}',
                                            style: AppTypography.cardSubtitle,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          l10n.viewDeity,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.saffron,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        const Icon(
                                          Icons.arrow_forward_ios,
                                          size: 11,
                                          color: AppColors.saffron,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
