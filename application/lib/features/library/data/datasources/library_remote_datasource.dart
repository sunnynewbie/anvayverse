import '../../../../core/network/api_service.dart';
import '../models/work_model.dart';

abstract class LibraryRemoteDataSource {
  Future<List<WorkModel>> getWorks({
    String? deityId,
    String? formId,
    String? language,
    String? script,
    String? search,
    int page = 1,
    int limit = 50,
  });

  Future<WorkModel> getWorkBySlug(String slug);
  Future<List<String>> getSearchSuggestions({String? language});
}

class LibraryRemoteDataSourceImpl implements LibraryRemoteDataSource {
  final ApiService apiService;

  LibraryRemoteDataSourceImpl({required this.apiService});

  @override
  Future<List<String>> getSearchSuggestions({String? language}) async {
    final langKey = language ?? 'en';
    final suggestions = <String>{};

    try {
      final forms = await apiService.getForms();
      for (final item in forms) {
        if (item is Map<String, dynamic>) {
          final val = item[langKey] ?? item['gujlish'] ?? item['en'] ?? item['gu'];
          if (val is String && val.trim().isNotEmpty) {
            suggestions.add(val.trim());
          }
        }
      }
    } catch (_) {}

    try {
      final rawWorks = await apiService.getWorks(limit: 6, language: language);
      final rawList = rawWorks['works'] ?? rawWorks['items'] ?? rawWorks['data'];
      if (rawList is List) {
        for (final item in rawList) {
          if (item is Map<String, dynamic> && item['title'] is Map<String, dynamic>) {
            final titleMap = item['title'] as Map<String, dynamic>;
            final val = titleMap[langKey] ?? titleMap['gujlish'] ?? titleMap['en'] ?? titleMap['gu'];
            if (val is String && val.trim().isNotEmpty) {
              suggestions.add(val.trim());
            }
          }
        }
      }
    } catch (_) {}

    return suggestions.take(8).toList();
  }

  @override
  Future<List<WorkModel>> getWorks({
    String? deityId,
    String? formId,
    String? language,
    String? script,
    String? search,
    int page = 1,
    int limit = 50,
  }) async {
    var response = await apiService.getWorks(
      deityId: deityId,
      formId: formId,
      language: language,
      script: script,
      search: search,
      page: page,
      limit: limit,
    );

    var rawList = response['works'] ?? response['items'] ?? response['data'];

    // If querying with a language filter returns empty (e.g. live backend works
    // are stored with unified multilingual titles/stanzas rather than per-locale docs),
    // retry gracefully without the language query parameter to retrieve the catalog.
    if ((rawList == null || (rawList is List && rawList.isEmpty)) && language != null) {
      response = await apiService.getWorks(
        deityId: deityId,
        formId: formId,
        language: null,
        script: script,
        search: search,
        page: page,
        limit: limit,
      );
      rawList = response['works'] ?? response['items'] ?? response['data'];
    }

    if (rawList is List) {
      return rawList
          .whereType<Map<String, dynamic>>()
          .map(WorkModel.fromJson)
          .toList();
    }
    return <WorkModel>[];
  }

  @override
  Future<WorkModel> getWorkBySlug(String slug) async {
    final map = await apiService.getWorkBySlug(slug);
    return WorkModel.fromJson(map);
  }
}

