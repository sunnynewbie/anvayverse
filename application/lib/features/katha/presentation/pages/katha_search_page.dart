import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/localization/bloc/locale_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../domain/entities/story.dart';
import '../../domain/usecases/search_katha_usecase.dart';
import '../widgets/katha_app_bar.dart';
import '../widgets/katha_story_card.dart';

class KathaSearchPage extends StatefulWidget {
  final bool showAppBar;

  const KathaSearchPage({super.key, this.showAppBar = true});

  @override
  State<KathaSearchPage> createState() => _KathaSearchPageState();
}

class _KathaSearchPageState extends State<KathaSearchPage> {
  final TextEditingController _searchController = TextEditingController();
  List<KathaStory> _results = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _results = [];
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

  Future<void> _onSearch(String query, String lang) async {
    final q = query.trim();
    if (q.isEmpty) {
      setState(() {
        _results = [];
        _isLoading = false;
      });
      return;
    }

    setState(() => _isLoading = true);

    try {
      final res = await sl<SearchKathaUseCase>()(q, languageCode: lang);
      if (mounted) {
        setState(() {
          _results = res.dataOrNull ?? [];
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _results = [];
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeLanguage = context.watch<LocaleBloc>().state.locale.languageCode;
    final l10n = AppLocalizations.of(context);

    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBack(context);
      },
      child: Scaffold(
        backgroundColor: AppColors.pearlSurface,
        appBar: widget.showAppBar
            ? KathaAppBar(
                title: l10n.kathaSearchTitle,
                subtitle: l10n.kathaSubtitle,
                onBack: () => _handleBack(context),
              )
            : null,
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _searchController,
                autofocus: widget.showAppBar,
                decoration: InputDecoration(
                  hintText: l10n.kathaSearchHint,
                  prefixIcon: const Icon(Icons.search, color: AppColors.saffron),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: AppColors.textSecondary),
                          onPressed: () {
                            _searchController.clear();
                            _onSearch('', activeLanguage);
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: AppColors.cardSurface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.saffron, width: 2),
                  ),
                ),
                onChanged: (val) => _onSearch(val, activeLanguage),
              ),
            ),
            if (_isLoading)
              const LinearProgressIndicator(color: AppColors.saffron, backgroundColor: AppColors.saffronLight),
            Expanded(
              child: _results.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.search_off, size: 56, color: AppColors.textSecondary),
                          const SizedBox(height: 12),
                          Text(
                            activeLanguage == 'gu'
                                ? 'કોઈ કથા મળી નથી'
                                : (activeLanguage == 'hi' ? 'कोई कथा नहीं मिली' : 'No matching stories found'),
                            style: AppTypography.cardTitle.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(16, 0, 16, widget.showAppBar ? 16 : 96),
                      itemCount: _results.length,
                      itemBuilder: (context, index) {
                        final story = _results[index];
                        return KathaStoryCard(
                          story: story,
                          activeLanguage: activeLanguage,
                          onTap: () => context.push('/katha/story/${story.id}', extra: story),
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
