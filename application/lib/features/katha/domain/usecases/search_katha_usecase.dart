import '../../../../core/utils/indic_transliterator.dart';
import '../../../../core/utils/result.dart';
import '../entities/search_results.dart';
import '../repositories/katha_repository.dart';

class SearchKathaUseCase {
  final KathaRepository repository;

  SearchKathaUseCase(this.repository);

  /// Searches for [query] as typed and, for Gujarati or Devanagari, in the
  /// other of the two scripts as well.
  Future<Result<KathaSearchResults>> call(String query, {String languageCode = 'gu'}) async {
    final typed = await repository.search(query, languageCode: languageCode);
    var results = typed.dataOrNull;
    if (results == null) return typed;
    for (final spelling in IndicTransliterator.otherSpellings(query)) {
      final other = await repository.search(spelling, languageCode: languageCode);
      results = results!.merge(other.dataOrNull ?? const KathaSearchResults(), spelling);
    }
    return Success(results!);
  }
}
