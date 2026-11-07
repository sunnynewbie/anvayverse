import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../../../reader/presentation/bloc/reader_bloc.dart';
import '../bloc/search_bloc.dart';

class SearchPage extends StatefulWidget {
  final SearchBloc? searchBloc;

  const SearchPage({super.key, this.searchBloc});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage>
    with AutomaticKeepAliveClientMixin {
  final TextEditingController _searchController = TextEditingController();

  SearchBloc get _bloc => widget.searchBloc ?? context.read<SearchBloc>();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bloc = _bloc;
    if (bloc.state.status == SearchStatus.initial) {
      final lang = Localizations.localeOf(context).languageCode;
      bloc.add(InitSearchEvent(languageCode: lang));
    }
  }

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String val) {
    _bloc.add(SearchQueryChangedEvent(val));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context);

    return BlocConsumer<SearchBloc, SearchState>(
      bloc: widget.searchBloc,
      listenWhen: (previous, current) => previous.query != current.query,
      listener: (context, state) {
        if (_searchController.text != state.query) {
          _searchController.text = state.query;
          _searchController.selection = TextSelection.fromPosition(
            TextPosition(offset: state.query.length),
          );
        }
      },
      builder: (context, state) {
        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.searchTitle, style: AppTypography.sectionHeader),
              const SizedBox(height: 1),
              Text(
                l10n.searchSubtitle,
                style: AppTypography.cardSubtitle.copyWith(fontSize: 10),
              ),
              const SizedBox(height: 14),

              // Search Input Bar
              AppTextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                hintText: l10n.searchHint,
                prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.textMuted),
                showClearButton: true,
                semanticLabel: '${l10n.searchTitle}, ${l10n.searchHint}',
              ),
              const SizedBox(height: 10),

              // Suggestion Chips (Dynamically fetched from API / BLoC)
              if (state.isLoadingSuggestions && state.suggestions.isEmpty)
                const SizedBox(height: 32)
              else if (state.suggestions.isNotEmpty)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: state.suggestions.map((sug) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ActionChip(
                          label: Text(sug),
                          labelStyle: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                          backgroundColor: AppColors.cardSurface,
                          side: const BorderSide(color: AppColors.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          onPressed: () {
                            _onSearchChanged(sug);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              const SizedBox(height: 16),

              // Search Results
              if (state.status == SearchStatus.loading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: CircularProgressIndicator(color: AppColors.saffron),
                  ),
                )
              else if (state.searchResults.isEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  alignment: Alignment.center,
                  child: Text(
                    l10n.noResults,
                    style: AppTypography.cardSubtitle,
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: state.searchResults.length,
                  itemBuilder: (context, index) {
                    final work = state.searchResults[index];
                    return WorkCardTile(
                      work: work,
                      onTap: () {
                        context.read<ReaderBloc>().add(OpenWorkForReadingEvent(work));
                        context.push(AppRoutes.reader);
                      },
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}
