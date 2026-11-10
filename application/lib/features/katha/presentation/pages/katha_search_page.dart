import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/localization/bloc/locale_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../data/datasources/katha_mock_data.dart';
import '../../domain/entities/story.dart';
import '../widgets/katha_app_bar.dart';
import '../widgets/katha_story_card.dart';

class KathaSearchPage extends StatefulWidget {
  const KathaSearchPage({super.key});

  @override
  State<KathaSearchPage> createState() => _KathaSearchPageState();
}

class _KathaSearchPageState extends State<KathaSearchPage> {
  final TextEditingController _searchController = TextEditingController();
  List<KathaStory> _results = [];

  @override
  void initState() {
    super.initState();
    _results = KathaMockData.stories;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _handleBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.katha);
    }
  }

  void _onSearch(String query, String lang) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) {
      setState(() => _results = KathaMockData.stories);
      return;
    }
    setState(() {
      _results = KathaMockData.stories.where((s) {
        final title = s.getTitle(lang).toLowerCase();
        final intro = s.getIntroduction(lang).toLowerCase();
        final titleEn = s.titleEn.toLowerCase();
        final titleGu = s.titleGu.toLowerCase();
        return title.contains(q) || intro.contains(q) || titleEn.contains(q) || titleGu.contains(q);
      }).toList();
    });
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
          title: activeLanguage == 'gu' ? 'કથા શોધો' : 'Search Katha',
          subtitle: 'રામાયણ, મહાભારત અને પુરાણો',
          onBack: () => _handleBack(context),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _searchController,
                onChanged: (val) => _onSearch(val, activeLanguage),
                decoration: InputDecoration(
                  hintText: activeLanguage == 'gu' ? 'કથા, પાત્ર અથવા ઘટના શોધો...' : 'Search story or event...',
                  prefixIcon: const Icon(Icons.search, color: AppColors.saffron),
                  filled: true,
                  fillColor: AppColors.cardSurface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppColors.saffron),
                  ),
                ),
              ),
            ),
            Expanded(
              child: _results.isEmpty
                  ? Center(
                      child: Text(
                        activeLanguage == 'gu' ? 'કોઈ કથા મળી નથી.' : 'No matching stories found.',
                        style: AppTypography.cardSubtitle,
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _results.length,
                      itemBuilder: (context, index) {
                        final story = _results[index];
                        return KathaStoryCard(
                          story: story,
                          activeLanguage: activeLanguage,
                          onTap: () => context.push('/katha/story/${story.id}'),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
