import 'package:dio/dio.dart';
import 'api_endpoints.dart';
import 'dio_client.dart';

abstract class ApiService {
  Future<Map<String, dynamic>> getHealth();

  Future<Map<String, dynamic>> getWorks({
    String? deityId,
    String? formId,
    String? language,
    String? script,
    List<String>? occasionIds,
    String? search,
    int page = 1,
    int limit = 50,
  });

  Future<Map<String, dynamic>> getWorkBySlug(String slug);

  Future<List<dynamic>> getDeities({String? parentId});

  Future<Map<String, dynamic>> getDeityById(String id);

  Future<List<dynamic>> getForms();

  Future<Map<String, dynamic>> getFormById(String id);

  Future<List<dynamic>> getOccasions({String? group});

  Future<Map<String, dynamic>> getOccasionById(String id);

  Future<Map<String, dynamic>> getRightsRegister(String slug);

  Future<List<dynamic>> getContentVersions();

  Future<Map<String, dynamic>> getLatestContentVersion();

  Future<List<dynamic>> getMediaAssets({
    String? category,
    String? categoryId,
    String? screenContext,
  });

  Future<Map<String, dynamic>> getMediaAssetById(String id);

  Future<Map<String, dynamic>> getDeityRawSources(String id, {int page = 1, int limit = 20});

  Future<Map<String, dynamic>> getFormRawSources(String id, {int page = 1, int limit = 20});

  Future<List<dynamic>> getLanguages();

  Future<Map<String, dynamic>> getLanguageTranslations(String code);
}

class ApiServiceImpl implements ApiService {
  final DioClient dioClient;

  ApiServiceImpl({required this.dioClient});

  Dio get _dio => dioClient.dio;

  @override
  Future<Map<String, dynamic>> getHealth() async {
    final response = await _dio.get<Map<String, dynamic>>(ApiEndpoints.health);
    return response.data ?? <String, dynamic>{};
  }

  @override
  Future<Map<String, dynamic>> getWorks({
    String? deityId,
    String? formId,
    String? language,
    String? script,
    List<String>? occasionIds,
    String? search,
    int page = 1,
    int limit = 50,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
    };
    if (deityId != null && deityId.isNotEmpty) queryParams['deityId'] = deityId;
    if (formId != null && formId.isNotEmpty) queryParams['formId'] = formId;
    if (language != null && language.isNotEmpty) queryParams['language'] = language;
    if (script != null && script.isNotEmpty) queryParams['script'] = script;
    if (occasionIds != null && occasionIds.isNotEmpty) {
      queryParams['occasionIds'] = occasionIds.join(',');
    }
    if (search != null && search.isNotEmpty) queryParams['search'] = search;

    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.works,
      queryParameters: queryParams,
    );
    return response.data ?? <String, dynamic>{};
  }

  @override
  Future<Map<String, dynamic>> getWorkBySlug(String slug) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.workBySlug(slug),
    );
    return response.data ?? <String, dynamic>{};
  }

  @override
  Future<List<dynamic>> getDeities({String? parentId}) async {
    final queryParams = <String, dynamic>{};
    if (parentId != null && parentId.isNotEmpty) {
      queryParams['parentId'] = parentId;
    }
    final response = await _dio.get<dynamic>(
      ApiEndpoints.deities,
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );
    if (response.data is List) {
      return response.data as List<dynamic>;
    }
    return <dynamic>[];
  }

  @override
  Future<Map<String, dynamic>> getDeityById(String id) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.deityById(id),
    );
    return response.data ?? <String, dynamic>{};
  }

  @override
  Future<List<dynamic>> getForms() async {
    final response = await _dio.get<dynamic>(ApiEndpoints.forms);
    if (response.data is List) {
      return response.data as List<dynamic>;
    }
    return <dynamic>[];
  }

  @override
  Future<Map<String, dynamic>> getFormById(String id) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.formById(id),
    );
    return response.data ?? <String, dynamic>{};
  }

  @override
  Future<List<dynamic>> getOccasions({String? group}) async {
    final queryParams = <String, dynamic>{};
    if (group != null && group.isNotEmpty) {
      queryParams['group'] = group;
    }
    final response = await _dio.get<dynamic>(
      ApiEndpoints.occasions,
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );
    if (response.data is List) {
      return response.data as List<dynamic>;
    }
    return <dynamic>[];
  }

  @override
  Future<Map<String, dynamic>> getOccasionById(String id) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.occasionById(id),
    );
    return response.data ?? <String, dynamic>{};
  }

  @override
  Future<Map<String, dynamic>> getRightsRegister(String slug) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.rightsBySlug(slug),
    );
    return response.data ?? <String, dynamic>{};
  }

  @override
  Future<List<dynamic>> getContentVersions() async {
    final response = await _dio.get<dynamic>(ApiEndpoints.contentVersions);
    if (response.data is List) {
      return response.data as List<dynamic>;
    }
    return <dynamic>[];
  }

  @override
  Future<Map<String, dynamic>> getLatestContentVersion() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '${ApiEndpoints.contentVersions}/latest',
    );
    return response.data ?? <String, dynamic>{};
  }

  @override
  Future<List<dynamic>> getMediaAssets({
    String? category,
    String? categoryId,
    String? screenContext,
  }) async {
    final queryParams = <String, dynamic>{};
    if (category != null && category.isNotEmpty) queryParams['category'] = category;
    if (categoryId != null && categoryId.isNotEmpty) queryParams['categoryId'] = categoryId;
    if (screenContext != null && screenContext.isNotEmpty) queryParams['screenContext'] = screenContext;

    final response = await _dio.get<dynamic>(
      ApiEndpoints.mediaAssets,
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );
    if (response.data is List) {
      return response.data as List<dynamic>;
    }
    return <dynamic>[];
  }

  @override
  Future<Map<String, dynamic>> getMediaAssetById(String id) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.mediaAssetById(id),
    );
    return response.data ?? <String, dynamic>{};
  }

  @override
  Future<Map<String, dynamic>> getDeityRawSources(String id, {int page = 1, int limit = 20}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.deityRawSources(id),
      queryParameters: {'page': page, 'limit': limit},
    );
    return response.data ?? <String, dynamic>{};
  }

  @override
  Future<Map<String, dynamic>> getFormRawSources(String id, {int page = 1, int limit = 20}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.formRawSources(id),
      queryParameters: {'page': page, 'limit': limit},
    );
    return response.data ?? <String, dynamic>{};
  }

  @override
  Future<List<dynamic>> getLanguages() async {
    final response = await _dio.get<Map<String, dynamic>>(ApiEndpoints.languages);
    final data = response.data;
    if (data != null && data['languages'] is List) {
      return data['languages'] as List<dynamic>;
    }
    return <dynamic>[];
  }

  @override
  Future<Map<String, dynamic>> getLanguageTranslations(String code) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.languageTranslations(code),
    );
    final data = response.data;
    if (data != null && data['translations'] is Map<String, dynamic>) {
      return data['translations'] as Map<String, dynamic>;
    }
    return <String, dynamic>{};
  }
}

