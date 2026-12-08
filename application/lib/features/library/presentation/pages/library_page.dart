import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/filter_pill_bar.dart';
import '../../../../shared/widgets/work_card_tile.dart';
import '../../../reader/presentation/bloc/reader_bloc.dart';
import '../bloc/library_bloc.dart';

class LibraryPage extends StatefulWidget {
  final String? initialCategory;
  final String? initialDeityId;

  const LibraryPage({
    super.key,
    this.initialCategory,
    this.initialDeityId,
  });

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage>
    with AutomaticKeepAliveClientMixin {
  @override
  void initState() {
    super.initState();
    final currentState = context.read<LibraryBloc>().state;
    if (currentState is! LibraryLoaded) {
      context.read<LibraryBloc>().add(LoadWorksEvent(
            initialCategory: widget.initialCategory,
            initialDeityId: widget.initialDeityId,
          ));
    } else {
      if (widget.initialCategory != null &&
          widget.initialCategory != currentState.selectedCategory) {
        context
            .read<LibraryBloc>()
            .add(FilterCategoryEvent(widget.initialCategory!));
      } else if (widget.initialDeityId != null &&
          widget.initialDeityId != currentState.selectedDeityId) {
        context
            .read<LibraryBloc>()
            .add(FilterByDeityEvent(widget.initialDeityId!));
      }
    }
  }

  @override
  void didUpdateWidget(covariant LibraryPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialCategory != null &&
        widget.initialCategory != oldWidget.initialCategory) {
      context
          .read<LibraryBloc>()
          .add(FilterCategoryEvent(widget.initialCategory!));
    } else if (widget.initialDeityId != null &&
        widget.initialDeityId != oldWidget.initialDeityId) {
      context
          .read<LibraryBloc>()
          .add(FilterByDeityEvent(widget.initialDeityId!));
    }
  }

  @override
  bool get wantKeepAlive => true;

  List<FilterPillItem> _buildCategoryPills(
    BuildContext context,
    LibraryLoaded state,
    AppLocalizations l10n,
  ) {
    final counts = state.categoryCounts;
    final pills = <FilterPillItem>[
      FilterPillItem(id: 'all', label: '${l10n.viewAll} (${state.allWorks.length})'),
    ];
    final formKeys = [
      'stotra',
      'ashtak',
      'aarti',
      'chalisa',
      'stuti',
      'kavach',
      'sahastranama',
      'mantra',
      'bhajan',
    ];
    for (final formKey in formKeys) {
      final count = counts[formKey] ?? 0;
      if (count > 0) {
        pills.add(FilterPillItem(
          id: formKey,
          label: '${l10n.formName(formKey)} ($count)',
        ));
      }
    }
    return pills;
  }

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

          if (state is LibraryError) {
            final l10n = AppLocalizations.of(context);
            final msg = state.message == 'loadError' ||
                    state.message == 'Failed to load library works'
                ? l10n.loadError
                : state.message;
            return Center(child: Text(msg));
          }

          if (state is LibraryLoaded) {
            return CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  sliver: SliverToBoxAdapter(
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
                                    l10n.libraryTitle,
                                    style: AppTypography.sectionHeader,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    l10n.libraryTagline,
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
                                '${state.displayedWorks.length} ${l10n.worksCount}',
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

                        // Category Filter Pills (Figma 1:1)
                        FilterPillBar(
                          items: _buildCategoryPills(context, state, l10n),
                          selectedId: state.selectedCategory,
                          onSelected: (cat) {
                            context.read<LibraryBloc>().add(FilterCategoryEvent(cat));
                          },
                        ),
                        if (state.selectedDeityId != null) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.saffronLight,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppColors.saffron.withValues(alpha: 0.3),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text('🕉️ ', style: TextStyle(fontSize: 12)),
                                    Text(
                                      state.displayedWorks.isNotEmpty
                                          ? state.displayedWorks.first.deity.forLocale(
                                              Localizations.localeOf(context).languageCode,
                                            )
                                          : state.selectedDeityId!,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.saffron,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    InkWell(
                                      onTap: () {
                                        context
                                            .read<LibraryBloc>()
                                            .add(const FilterCategoryEvent('all'));
                                      },
                                      child: const Icon(
                                        Icons.close,
                                        size: 14,
                                        color: AppColors.saffron,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (state.displayedWorks.isEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
                    sliver: SliverToBoxAdapter(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 40),
                        alignment: Alignment.center,
                        child: Text(
                          l10n.noWorks,
                          style: AppTypography.cardSubtitle,
                        ),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
                    sliver: SliverList.builder(
                      itemCount: state.displayedWorks.length,
                      itemBuilder: (context, index) {
                        final work = state.displayedWorks[index];
                        return WorkCardTile(
                          work: work,
                          onTap: () {
                            context.read<ReaderBloc>().add(
                                  OpenWorkForReadingEvent(work),
                                );
                            context.push(AppRoutes.reader);
                          },
                        );
                      },
                    ),
                  ),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
