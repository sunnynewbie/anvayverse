import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/localization/bloc/locale_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../../deities/presentation/bloc/deity_bloc.dart';
import '../../../library/presentation/bloc/library_bloc.dart';
import '../../../navigation/presentation/bloc/navigation_bloc.dart';
import '../../../reader/presentation/bloc/reader_bloc.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../bloc/home_bloc.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with AutomaticKeepAliveClientMixin {
  @override
  void initState() {
    super.initState();
    // Trigger data load with active locale when the page is first visited
    final lang = context.read<LocaleBloc>().state.locale.languageCode;
    if (context.read<HomeBloc>().state is HomeInitial) {
      context.read<HomeBloc>().add(LoadHomeFeedEvent(languageCode: lang));
    }
    if (context.read<DeityBloc>().state is DeityInitial) {
      context.read<DeityBloc>().add(LoadDeitiesEvent(languageCode: lang));
    }
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final lang = context.read<LocaleBloc>().state.locale.languageCode;

    return RefreshIndicator(
      onRefresh: () async {
        // Refresh data on manual pull-down
        context.read<HomeBloc>().add(LoadHomeFeedEvent(languageCode: lang));
        context.read<DeityBloc>().add(LoadDeitiesEvent(languageCode: lang));
      },
      child: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          if (state is HomeLoading || state is HomeInitial) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.saffron),
            );
          }

          if (state is HomeError) {
            final l10n = AppLocalizations.of(context);
            final msg = state.message == 'loadError' ||
                    state.message == 'Something went wrong'
                ? l10n.loadError
                : state.message;
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.refresh, size: 48, color: AppColors.saffron),
                    const SizedBox(height: 12),
                    Text(
                      msg,
                      style: AppTypography.cardTitle,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.saffron,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        context.read<HomeBloc>().add(LoadHomeFeedEvent(languageCode: lang));
                        context.read<DeityBloc>().add(LoadDeitiesEvent(languageCode: lang));
                      },
                      child: Text(l10n.retry),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is HomeLoaded) {
            return CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. HERO CARD: આજનો વિશેષ પાઠ (Figma: Dynamic Daily Featured)
                        _buildHeroCard(context, state),
                        const SizedBox(height: 16),

                        // 1.5 KATHA EMBEDDED STORYTELLING ENTRY CARD
                        _buildKathaBannerCard(context),
                        const SizedBox(height: 18),

                        // 2. SECTION: દેવ દર્શન (Deity Darshan Reel)
                        _buildDeitiesSection(context, state),
                        const SizedBox(height: 18),

                        // 3. SECTION: પ્રકાર અનુસાર સંગ્રહ (Category Grid)
                        _buildCategoriesGrid(context, state),
                        const SizedBox(height: 18),

                        // 4. SECTION HEADER: લોકપ્રિય મહાસ્તોત્રો
                        _buildMasterStotrasHeader(context),
                        const SizedBox(height: 10),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList.builder(
                    itemCount: state.popularWorks.length,
                    itemBuilder: (context, index) {
                      final work = state.popularWorks[index];
                      return WorkCardTile(
                        work: work,
                        onTap: () {
                          context.read<ReaderBloc>().add(OpenWorkForReadingEvent(work));
                          context.push(AppRoutes.reader);
                        },
                      );
                    },
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
                  sliver: SliverToBoxAdapter(
                    child: _buildSacredQuotePill(),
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

  
  Widget _buildHeroCard(BuildContext context, HomeLoaded state) {
    final work = state.featuredWork;
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.cardAlt, AppColors.saffronLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderAlt),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.saffron.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.saffron.withValues(alpha: 0.2),
                  ),
                ),
                child: Text(
                  state.featuredDayBadge,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.saffron,
                  ),
                ),
              ),
              Flexible(
                child: Text(
                  '${work.durationMin ?? 9} ${AppLocalizations.of(context).durationMin} • ${work.authorName ?? work.deity.forLocale(Localizations.localeOf(context).languageCode)}',
                  style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            work.title.forLocale(Localizations.localeOf(context).languageCode),
            style: AppTypography.heroTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            '${work.title.gujlish} • ${work.deity.forLocale(Localizations.localeOf(context).languageCode)} ${work.form.forLocale(Localizations.localeOf(context).languageCode)}',
            style: AppTypography.heroSubtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              AppButton.primary(
                label: AppLocalizations.of(context).startChanting,
                icon: const Icon(Icons.play_arrow, size: 16, color: Colors.white),
                semanticLabel: '${work.title.gu} પાઠ શરૂ કરો, Start ${work.title.gujlish} recitation',
                onPressed: () {
                  context.read<ReaderBloc>().add(OpenWorkForReadingEvent(work));
                  context.push(AppRoutes.reader);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKathaBannerCard(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: '${l10n.kathaTitle}, ${l10n.kathaSubtitle}',
      hint: l10n.kathaSemanticsBanner,
      child: InkWell(
        onTap: () => context.push(AppRoutes.katha),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.cardSurface, AppColors.saffronLight],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.borderAlt),
            boxShadow: const [
              BoxShadow(
                color: Color(0x06000000),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  width: 58,
                  height: 58,
                  color: AppColors.saffron.withValues(alpha: 0.1),
                  child: const Center(
                    child: Text(
                      '📜',
                      style: TextStyle(fontSize: 28),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.saffron,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'KATHA',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          l10n.kathaBannerTag,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.saffron,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.kathaBannerTitle,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.kathaBannerSubtitle,
                      style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                size: 14,
                color: AppColors.saffron,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDeitiesSection(BuildContext context, HomeLoaded homeState) {
    return Column(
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
                    AppLocalizations.of(context).deityDarshanHeader,
                    style: AppTypography.sectionHeader,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 1),
                  Text(
                    AppLocalizations.of(context).deitySectionSubtitle,
                    style: AppTypography.cardSubtitle.copyWith(fontSize: 10),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: () {
                context.read<NavigationBloc>().add(const ChangeTabEvent(AppTab.deities));
                context.go(AppRoutes.deities);
              },
              child: Text(
                '${AppLocalizations.of(context).viewAll} (${homeState.totalDeitiesCount}) →',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: AppColors.saffron,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        BlocBuilder<DeityBloc, DeityState>(
          builder: (context, state) {
            final deitiesList = (state is DeityLoaded && state.displayedDeities.isNotEmpty)
                ? state.displayedDeities
                : homeState.deities;

            if (deitiesList.isNotEmpty) {
              return SizedBox(
                height: 94,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  physics: const ClampingScrollPhysics(),
                  itemCount: deitiesList.length,
                  itemBuilder: (context, index) {
                    final deity = deitiesList[index];
                    return DeityAvatarTile(
                      deity: deity,
                      onTap: () {
                        context.read<LibraryBloc>().add(FilterByDeityEvent(deity.id));
                        context.read<NavigationBloc>().add(const ChangeTabEvent(AppTab.library));
                        context.go('${AppRoutes.library}?deity=${deity.id}');
                      },
                    );
                  },
                ),
              );
            }
            return const SizedBox(height: 94);
          },
        ),
      ],
    );
  }

  Widget _buildCategoriesGrid(BuildContext context, HomeLoaded homeState) {
    final aartiCount = homeState.categoryCounts['aarti'] ?? 0;
    final chalisaCount = homeState.categoryCounts['chalisa'] ?? 0;
    final ashtakCount = homeState.categoryCounts['ashtak'] ?? 0;
    final stotraCount = (homeState.categoryCounts['stotra'] ?? 0) + (homeState.categoryCounts['stuti'] ?? 0);
    final l10n = AppLocalizations.of(context);

    final String aartiTitle = '${l10n.formAarti} ($aartiCount)';
    final String aartiSub = l10n.categoryAartiSub;

    final String chalisaTitle = '${l10n.formChalisa} ($chalisaCount)';
    final String chalisaSub = l10n.categoryChalisaSub;

    final String ashtakTitle = '${l10n.formAshtak} ($ashtakCount)';
    final String ashtakSub = l10n.categoryAshtakSub;

    final String stotraTitle = '${l10n.formStotra}-${l10n.formStuti} ($stotraCount)';
    final String stotraSub = l10n.categoryStotraSub;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                AppLocalizations.of(context).categoriesSectionHeader,
                style: AppTypography.sectionHeader,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${AppLocalizations.of(context).allWorks} (${homeState.totalWorksCount})',
              style: AppTypography.cardSubtitle.copyWith(fontSize: 10),
            ),
          ],
        ),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 2.0,
          children: [
            _buildCategoryTile(context, '🪔', aartiTitle, aartiSub, 'aarti'),
            _buildCategoryTile(context, '🚩', chalisaTitle, chalisaSub, 'chalisa'),
            _buildCategoryTile(context, '🪷', ashtakTitle, ashtakSub, 'ashtak'),
            _buildCategoryTile(context, '📜', stotraTitle, stotraSub, 'stotra'),
          ],
        ),
      ],
    );
  }

  Widget _buildCategoryTile(
    BuildContext context,
    String icon,
    String title,
    String subtitle,
    String categoryId,
  ) {
    return Semantics(
      label: '$title, $subtitle',
      button: true,
      child: InkWell(
        onTap: () {
          context.read<LibraryBloc>().add(FilterCategoryEvent(categoryId));
          context.read<NavigationBloc>().add(const ChangeTabEvent(AppTab.library));
          context.go('${AppRoutes.library}?category=$categoryId');
        },
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.cardSurface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Text(icon, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: AppTypography.cardTitle.copyWith(fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 1),
                    Text(
                      subtitle,
                      style: AppTypography.cardSubtitle.copyWith(fontSize: 9),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMasterStotrasHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            AppLocalizations.of(context).masterStotrasSectionHeader,
            style: AppTypography.sectionHeader,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          AppLocalizations.of(context).dualScriptBadge,
          style: AppTypography.cardSubtitle.copyWith(
            fontSize: 10,
            color: AppColors.saffron,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildSacredQuotePill() {
    return Builder(
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
          decoration: BoxDecoration(
            color: AppColors.cardAlt,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Text(
                l10n.sacredQuote,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: AppColors.saffron,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 2),
              Text(
                l10n.sacredQuoteSub,
                style: const TextStyle(fontSize: 9, color: AppColors.textMuted),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );
  }
}

