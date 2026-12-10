import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/bookmark.dart';
import '../../domain/entities/reading_position.dart';
import '../../domain/entities/report.dart';
import '../../domain/entities/segment.dart';
import '../../domain/entities/story.dart';
import '../../domain/entities/universe.dart';

abstract class KathaLocalDataSource {
  // Reading positions & user state
  Future<List<KathaReadingPosition>> getReadingPositions();
  Future<void> saveReadingPosition(KathaReadingPosition position);
  Future<List<KathaBookmark>> getBookmarks();
  Future<void> addBookmark(KathaBookmark bookmark);
  Future<void> removeBookmark(String bookmarkId);
  /// Queues a report until it has been uploaded.
  Future<void> saveReport(KathaReport report);
  Future<List<KathaReport>> getPendingReports();
  Future<void> removePendingReport(String reportId);

  // High-level SWR Caching
  Future<List<KathaUniverse>?> getCachedUniverses();
  Future<void> cacheUniverses(List<KathaUniverse> universes);
  Future<List<KathaStory>?> getCachedStories(String universeId);
  Future<void> cacheStories(String universeId, List<KathaStory> stories);
  Future<KathaStory?> getCachedStory(String storyId);
  Future<void> cacheStory(KathaStory story);
  Future<KathaSegment?> getCachedSegment(String segmentId);
  Future<void> cacheSegment(KathaSegment segment);
  /// The copy cached for [languageCode], or any other language of the story if
  /// that one was never downloaded.
  Future<List<KathaSegment>?> getCachedSegments(String storyId, {required String languageCode});
  Future<void> cacheSegments(String storyId, List<KathaSegment> segments, {required String languageCode});
}

class KathaLocalDataSourceImpl implements KathaLocalDataSource {
  static const String _keyPositions = 'katha_reading_positions_v1';
  static const String _keyBookmarks = 'katha_bookmarks_v1';
  static const String _keyReports = 'katha_reports_v1';
  static const String _keyUniverses = 'katha_cached_universes_v2';
  static const String _keyPrefixStories = 'katha_cached_stories_v2_';
  static const String _keyPrefixStory = 'katha_cached_story_v2_';
  static const String _keyPrefixSegment = 'katha_cached_segment_v2_';
  static const String _keyPrefixSegments = 'katha_cached_segments_v3_';
  // Written before the cache was split by language.
  static const String _keyPrefixSegmentsLegacy = 'katha_cached_segments_v2_';

  @override
  Future<List<KathaReadingPosition>> getReadingPositions() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_keyPositions) ?? [];
    return rawList.map((item) {
      final map = jsonDecode(item) as Map<String, dynamic>;
      final segmentIndex = map['segmentIndex'] as int? ?? 0;
      final totalSegments = map['totalSegments'] as int? ?? 1;
      return KathaReadingPosition(
        storyId: map['storyId'] as String,
        storyTitle: map['storyTitle'] as String,
        universeId: map['universeId'] as String,
        universeTitle: map['universeTitle'] as String,
        languageCode: map['languageCode'] as String? ?? 'gu',
        segmentId: map['segmentId'] as String,
        blockId: map['blockId'] as String?,
        segmentIndex: segmentIndex,
        totalSegments: totalSegments,
        scrollOffset: (map['scrollOffset'] as num?)?.toDouble() ?? 0.0,
        updatedAt: DateTime.tryParse(map['updatedAt'] as String? ?? '') ?? DateTime.now(),
        // Saved before the flag existed: the last scene was what counted then.
        completed: map['completed'] as bool? ?? segmentIndex + 1 >= totalSegments,
      );
    }).toList();
  }

  @override
  Future<void> saveReadingPosition(KathaReadingPosition position) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await getReadingPositions();
    final updated = current.where((p) => p.storyId != position.storyId).toList();
    // Having finished a story is kept when it is opened again.
    final wasCompleted = current.any((p) => p.storyId == position.storyId && p.completed);
    updated.insert(0, wasCompleted && !position.completed ? position.asCompleted() : position);

    final rawList = updated.map((p) => jsonEncode({
      'storyId': p.storyId,
      'storyTitle': p.storyTitle,
      'universeId': p.universeId,
      'universeTitle': p.universeTitle,
      'languageCode': p.languageCode,
      'segmentId': p.segmentId,
      'blockId': p.blockId,
      'segmentIndex': p.segmentIndex,
      'totalSegments': p.totalSegments,
      'scrollOffset': p.scrollOffset,
      'updatedAt': p.updatedAt.toIso8601String(),
      'completed': p.completed,
    })).toList();

    await prefs.setStringList(_keyPositions, rawList);
  }

  @override
  Future<List<KathaBookmark>> getBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_keyBookmarks) ?? [];
    return rawList.map((item) {
      final map = jsonDecode(item) as Map<String, dynamic>;
      return KathaBookmark(
        id: map['id'] as String,
        type: KathaBookmarkType.values
                .where((t) => t.name == map['type'])
                .firstOrNull ??
            KathaBookmarkType.segment,
        storyId: map['storyId'] as String,
        storyTitle: map['storyTitle'] as String,
        universeId: map['universeId'] as String,
        segmentId: map['segmentId'] as String?,
        segmentTitle: map['segmentTitle'] as String?,
        snippet: map['snippet'] as String?,
        createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ?? DateTime.now(),
      );
    }).toList();
  }

  @override
  Future<void> addBookmark(KathaBookmark bookmark) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await getBookmarks();
    final filtered = current.where((b) => b.id != bookmark.id).toList();
    filtered.insert(0, bookmark);

    final rawList = filtered.map((b) => jsonEncode({
      'id': b.id,
      'type': b.type.name,
      'storyId': b.storyId,
      'storyTitle': b.storyTitle,
      'universeId': b.universeId,
      if (b.segmentId != null) 'segmentId': b.segmentId,
      if (b.segmentTitle != null) 'segmentTitle': b.segmentTitle,
      if (b.snippet != null) 'snippet': b.snippet,
      'createdAt': b.createdAt.toIso8601String(),
    })).toList();

    await prefs.setStringList(_keyBookmarks, rawList);
  }

  @override
  Future<void> removeBookmark(String bookmarkId) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await getBookmarks();
    final updated = current.where((b) => b.id != bookmarkId).toList();

    final rawList = updated.map((b) => jsonEncode({
      'id': b.id,
      'type': b.type.name,
      'storyId': b.storyId,
      'storyTitle': b.storyTitle,
      'universeId': b.universeId,
      if (b.segmentId != null) 'segmentId': b.segmentId,
      if (b.segmentTitle != null) 'segmentTitle': b.segmentTitle,
      if (b.snippet != null) 'snippet': b.snippet,
      'createdAt': b.createdAt.toIso8601String(),
    })).toList();

    await prefs.setStringList(_keyBookmarks, rawList);
  }

  @override
  Future<void> saveReport(KathaReport report) async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_keyReports) ?? [];
    rawList.add(jsonEncode(report.toJson()));
    await prefs.setStringList(_keyReports, rawList);
  }

  @override
  Future<List<KathaReport>> getPendingReports() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_keyReports) ?? [])
        .map((raw) => KathaReport.fromJson(jsonDecode(raw) as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> removePendingReport(String reportId) async {
    final prefs = await SharedPreferences.getInstance();
    final kept = (prefs.getStringList(_keyReports) ?? [])
        .where((raw) => (jsonDecode(raw) as Map<String, dynamic>)['id'] != reportId)
        .toList();
    await prefs.setStringList(_keyReports, kept);
  }

  // --- High-Level Persistent Caching Implementation ---

  @override
  Future<List<KathaUniverse>?> getCachedUniverses() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyUniverses);
    if (raw == null) return null;
    try {
      final list = jsonDecode(raw) as List;
      return list.map((u) => KathaUniverse.fromJson(u as Map<String, dynamic>)).toList();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> cacheUniverses(List<KathaUniverse> universes) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(universes.map((u) => u.toJson()).toList());
    await prefs.setString(_keyUniverses, raw);
  }

  @override
  Future<List<KathaStory>?> getCachedStories(String universeId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_keyPrefixStories$universeId');
    if (raw == null) return null;
    try {
      final list = jsonDecode(raw) as List;
      return list.map((s) => KathaStory.fromJson(s as Map<String, dynamic>)).toList();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> cacheStories(String universeId, List<KathaStory> stories) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(stories.map((s) => s.toJson()).toList());
    await prefs.setString('$_keyPrefixStories$universeId', raw);
  }

  @override
  Future<KathaStory?> getCachedStory(String storyId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_keyPrefixStory$storyId');
    if (raw == null) return null;
    try {
      return KathaStory.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> cacheStory(KathaStory story) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_keyPrefixStory${story.id}', jsonEncode(story.toJson()));
    await prefs.setString('$_keyPrefixStory${story.slug}', jsonEncode(story.toJson()));
  }

  @override
  Future<KathaSegment?> getCachedSegment(String segmentId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_keyPrefixSegment$segmentId');
    if (raw == null) return null;
    try {
      return KathaSegment.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> cacheSegment(KathaSegment segment) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_keyPrefixSegment${segment.id}', jsonEncode(segment.toJson()));
    await prefs.setString('$_keyPrefixSegment${segment.canonicalSegmentKey}', jsonEncode(segment.toJson()));
  }

  @override
  Future<List<KathaSegment>?> getCachedSegments(String storyId, {required String languageCode}) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = [languageCode, 'gu', 'en', 'hi']
            .map((lang) => prefs.getString('$_keyPrefixSegments${lang}_$storyId'))
            .nonNulls
            .firstOrNull ??
        prefs.getString('$_keyPrefixSegmentsLegacy$storyId');
    if (raw == null) return null;
    try {
      final list = jsonDecode(raw) as List;
      return list.map((s) => KathaSegment.fromJson(s as Map<String, dynamic>)).toList();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> cacheSegments(String storyId, List<KathaSegment> segments, {required String languageCode}) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(segments.map((s) => s.toJson()).toList());
    await prefs.setString('$_keyPrefixSegments${languageCode}_$storyId', raw);
  }
}
