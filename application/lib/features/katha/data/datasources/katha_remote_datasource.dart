import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/report.dart';
import '../../domain/entities/segment.dart';
import '../../domain/entities/story.dart';
import '../../domain/entities/universe.dart';

abstract class KathaRemoteDataSource {
  Future<List<KathaUniverse>> getUniverses({int? page, int? limit, String? status});
  Future<KathaUniverse> getUniverse(String id);
  Future<List<KathaStory>> getStories({String? universeId, String? lang, String? status, int? page, int? limit});
  Future<KathaStory> getStory(String idOrSlug, {String? lang});
  Future<List<KathaSegment>> getSegments(String storyId, {String? lang});
  Future<KathaSegment> getSegment(String segmentId, {String? lang});
  Future<List<KathaStory>> getFeed({String? lang});
  Future<List<KathaStory>> searchStories(String query, {String? lang});
  Future<void> submitReport(KathaReport report);
}

class KathaRemoteDataSourceImpl implements KathaRemoteDataSource {
  final DioClient dioClient;

  KathaRemoteDataSourceImpl({required this.dioClient});

  @override
  Future<List<KathaUniverse>> getUniverses({int? page, int? limit, String? status}) async {
    final queryParams = <String, dynamic>{};
    if (page != null) queryParams['page'] = page;
    if (limit != null) queryParams['limit'] = limit;
    if (status != null) queryParams['status'] = status;

    final response = await dioClient.dio.get(
      ApiEndpoints.kathaUniverses,
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );
    final data = response.data;
    if (data is Map && data['universes'] is List) {
      return (data['universes'] as List)
          .map((u) => KathaUniverse.fromJson(u as Map<String, dynamic>))
          .toList();
    } else if (data is List) {
      return data.map((u) => KathaUniverse.fromJson(u as Map<String, dynamic>)).toList();
    }
    return [];
  }

  @override
  Future<KathaUniverse> getUniverse(String id) async {
    final response = await dioClient.dio.get(ApiEndpoints.kathaUniverseById(id));
    final data = response.data;
    if (data is Map && data['universe'] is Map) {
      return KathaUniverse.fromJson(data['universe'] as Map<String, dynamic>);
    } else if (data is Map<String, dynamic>) {
      return KathaUniverse.fromJson(data);
    }
    throw Exception('Failed to parse universe response for $id');
  }

  @override
  Future<List<KathaStory>> getStories({
    String? universeId,
    String? lang,
    String? status,
    int? page,
    int? limit,
  }) async {
    final queryParams = <String, dynamic>{};
    if (universeId != null) queryParams['universeId'] = universeId;
    if (lang != null) queryParams['lang'] = lang;
    if (status != null) queryParams['status'] = status;
    if (page != null) queryParams['page'] = page;
    if (limit != null) queryParams['limit'] = limit;

    final response = await dioClient.dio.get(
      ApiEndpoints.kathaStories,
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );
    final data = response.data;
    if (data is Map && data['stories'] is List) {
      return (data['stories'] as List)
          .map((s) => KathaStory.fromJson(s as Map<String, dynamic>))
          .toList();
    } else if (data is List) {
      return data.map((s) => KathaStory.fromJson(s as Map<String, dynamic>)).toList();
    }
    return [];
  }

  @override
  Future<KathaStory> getStory(String idOrSlug, {String? lang}) async {
    final queryParams = <String, dynamic>{};
    if (lang != null) queryParams['lang'] = lang;

    final response = await dioClient.dio.get(
      ApiEndpoints.kathaStoryById(idOrSlug),
      queryParameters: queryParams,
    );
    final data = response.data;
    if (data is Map && data['story'] is Map) {
      return KathaStory.fromJson(data['story'] as Map<String, dynamic>);
    } else if (data is Map<String, dynamic>) {
      return KathaStory.fromJson(data);
    }
    throw Exception('Failed to parse story response for $idOrSlug');
  }

  @override
  Future<List<KathaSegment>> getSegments(String storyId, {String? lang}) async {
    final queryParams = <String, dynamic>{'storyId': storyId};
    if (lang != null) queryParams['lang'] = lang;

    dynamic data;
    try {
      final response = await dioClient.dio.get(
        ApiEndpoints.kathaSegments,
        queryParameters: queryParams,
      );
      data = response.data;
    } catch (_) {
      // Graceful fallback to route-parameterized story segments endpoint
      final fallbackParams = lang != null ? <String, dynamic>{'lang': lang} : null;
      final response = await dioClient.dio.get(
        ApiEndpoints.kathaStorySegments(storyId),
        queryParameters: fallbackParams,
      );
      data = response.data;
    }

    List<KathaSegment> segments = [];
    if (data is Map && data['segments'] is List) {
      segments = (data['segments'] as List)
          .map((s) => KathaSegment.fromJson(s as Map<String, dynamic>))
          .toList();
    } else if (data is List) {
      segments = data.map((s) => KathaSegment.fromJson(s as Map<String, dynamic>)).toList();
    }

    // If segments metadata arrived without content blocks (e.g. from listing route),
    // fetch full localized blocks in parallel via individual segment endpoint.
    final needsHydration = segments.isNotEmpty &&
        segments.any((s) => s.localizedBlocks.isEmpty);

    if (needsHydration) {
      final hydrated = await Future.wait(
        segments.map((s) async {
          if (s.localizedBlocks.isNotEmpty) return s;
          try {
            return await getSegment(s.id, lang: lang);
          } catch (_) {
            return s;
          }
        }),
      );
      return hydrated;
    }

    return segments;
  }

  @override
  Future<KathaSegment> getSegment(String segmentId, {String? lang}) async {
    final queryParams = <String, dynamic>{};
    if (lang != null) queryParams['lang'] = lang;

    final response = await dioClient.dio.get(
      ApiEndpoints.kathaSegmentById(segmentId),
      queryParameters: queryParams,
    );
    final data = response.data;
    if (data is Map && data['segment'] is Map) {
      return KathaSegment.fromJson(data['segment'] as Map<String, dynamic>);
    } else if (data is Map<String, dynamic>) {
      return KathaSegment.fromJson(data);
    }
    throw Exception('Failed to parse segment response for $segmentId');
  }

  @override
  Future<List<KathaStory>> getFeed({String? lang}) async {
    final queryParams = <String, dynamic>{};
    if (lang != null) queryParams['lang'] = lang;

    final response = await dioClient.dio.get(
      ApiEndpoints.kathaFeed,
      queryParameters: queryParams,
    );
    final data = response.data;
    if (data is Map && data['featuredStories'] is List) {
      return (data['featuredStories'] as List)
          .map((s) => KathaStory.fromJson(s as Map<String, dynamic>))
          .toList();
    } else if (data is Map && data['stories'] is List) {
      return (data['stories'] as List)
          .map((s) => KathaStory.fromJson(s as Map<String, dynamic>))
          .toList();
    } else if (data is List) {
      return data.map((s) => KathaStory.fromJson(s as Map<String, dynamic>)).toList();
    }
    return [];
  }

  @override
  Future<void> submitReport(KathaReport report) async {
    await dioClient.dio.post(ApiEndpoints.kathaReports, data: report.toJson());
  }

  @override
  Future<List<KathaStory>> searchStories(String query, {String? lang}) async {
    final queryParams = <String, dynamic>{'q': query};
    if (lang != null) queryParams['lang'] = lang;

    final response = await dioClient.dio.get(
      ApiEndpoints.kathaSearch,
      queryParameters: queryParams,
    );
    final data = response.data;
    if (data is Map && data['stories'] is List) {
      return (data['stories'] as List)
          .map((s) => KathaStory.fromJson(s as Map<String, dynamic>))
          .toList();
    } else if (data is Map && data['results'] is List) {
      return (data['results'] as List)
          .map((s) => KathaStory.fromJson(s as Map<String, dynamic>))
          .toList();
    } else if (data is List) {
      return data.map((s) => KathaStory.fromJson(s as Map<String, dynamic>)).toList();
    }
    return [];
  }
}
