import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/localization/bloc/locale_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/accessible_icon_button.dart';
import '../bloc/home/katha_home_bloc.dart';
import '../bloc/home/katha_home_event.dart';
import '../bloc/home/katha_home_state.dart';
import '../widgets/katha_app_bar.dart';
import '../widgets/katha_continue_reading_card.dart';
import '../widgets/katha_universe_card.dart';

class KathaHomePage extends StatefulWidget {
  const KathaHomePage({super.key});

  @override
  State<KathaHomePage> createState() => _KathaHomePageState();
}

class _KathaHomePageState extends State<KathaHomePage> {
  @override
  void initState() {
    super.initState();
    context.read<KathaHomeBloc>().add(const LoadKathaHomeEvent());
  }

  void _handleBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeLanguage = context.watch<LocaleBloc>().state.locale.languageCode;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBack(context);
      },
      child: Scaffold(
        backgroundColor: AppColors.pearlSurface,
        appBar: KathaAppBar(
          title: 'કથા • KATHA',
          subtitle: 'પવિત્ર ભારતીય કથા સાહિત્ય',
          onBack: () => _handleBack(context),
          actions: [
            AccessibleIconButton(
              icon: const Icon(Icons.search, color: AppColors.saffron, size: 20),
              semanticLabel: 'શોધો, Search Katha',
              onTap: () => context.push('/katha/search'),
            ),
            const SizedBox(width: 4),
            AccessibleIconButton(
              icon: const Icon(Icons.bookmark_outline, color: AppColors.saffron, size: 20),
              semanticLabel: 'બુકમાર્ક્સ, Bookmarks',
              onTap: () => context.push('/katha/bookmarks'),
            ),
          ],
        ),
        body: RefreshIndicator(
          color: AppColors.saffron,
          onRefresh: () async {
            context.read<KathaHomeBloc>().add(const LoadKathaHomeEvent());
          },
          child: BlocBuilder<KathaHomeBloc, KathaHomeState>(
            builder: (context, state) {
              if (state is KathaHomeLoading || state is KathaHomeInitial) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.saffron),
                );
              }

              if (state is KathaHomeError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline, size: 48, color: AppColors.saffron),
                        const SizedBox(height: 12),
                        Text(state.message, style: AppTypography.cardTitle, textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.saffron,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () => context.read<KathaHomeBloc>().add(const LoadKathaHomeEvent()),
                          child: const Text('ફરી પ્રયાસ કરો (Retry)'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              if (state is KathaHomeLoaded) {
                final universes = state.data.universes;
                final continueReading = state.data.continueReading;

                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
                  children: [
                    // 1. CONTINUE READING (Shown ONLY when unfinished reading exists - Section 5.1)
                    if (continueReading.isNotEmpty) ...[
                      KathaContinueReadingCard(
                        position: continueReading.first,
                        onResume: () {
                          context.push('/katha/story/${continueReading.first.storyId}/read');
                        },
                      ),
                      const SizedBox(height: 22),
                    ],

                    // 2. EXPLORE BY UNIVERSE SECTION
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              activeLanguage == 'gu'
                                  ? 'સંગ્રહ અનુસાર કથાઓ'
                                  : activeLanguage == 'hi'
                                      ? 'गाथा संग्रह (Universe)'
                                      : 'Explore by Universe',
                              style: AppTypography.sectionHeader.copyWith(fontSize: 15),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              activeLanguage == 'gu'
                                  ? 'મહાકાવ્યો અને પુરાણોની પ્રમાણિત ગાથાઓ'
                                  : 'Authentic epics, puranas and ancient lore',
                              style: AppTypography.cardSubtitle,
                            ),
                          ],
                        ),
                        TextButton(
                          onPressed: () => context.push('/katha/explore'),
                          child: Text(
                            activeLanguage == 'gu' ? 'બધા જુઓ' : 'View all',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppColors.saffron,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // 2-Column Illustrated Universe Cards Grid
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: universes.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.76,
                      ),
                      itemBuilder: (context, index) {
                        final universe = universes[index];
                        return KathaUniverseCard(
                          universe: universe,
                          activeLanguage: activeLanguage,
                          onTap: () {
                            context.push('/katha/universe/${universe.id}');
                          },
                        );
                      },
                    ),
                  ],
                );
              }

              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }
}
