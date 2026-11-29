import 'package:equatable/equatable.dart';
import 'content_block.dart';
import 'source.dart';
import 'universe.dart';

class KathaSegment extends Equatable {
  final String id;
  final String storyId;
  final String canonicalSegmentKey;
  final int displayOrder;
  final String? titleEn;
  final String? titleGu;
  final String? titleHi;
  final Map<String, List<KathaContentBlock>> localizedBlocks;
  final List<KathaSource> sources;
  final KathaContentStatus status;

  const KathaSegment({
    required this.id,
    required this.storyId,
    required this.canonicalSegmentKey,
    required this.displayOrder,
    this.titleEn,
    this.titleGu,
    this.titleHi,
    required this.localizedBlocks,
    this.sources = const [],
    this.status = KathaContentStatus.published,
  });

  String? getTitle(String lang) {
    if (lang == 'gu') return (titleGu != null && titleGu!.isNotEmpty) ? titleGu : titleEn;
    if (lang == 'hi') return (titleHi != null && titleHi!.isNotEmpty) ? titleHi : titleEn;
    return (titleEn != null && titleEn!.isNotEmpty) ? titleEn : (titleGu ?? titleHi);
  }

  List<KathaContentBlock> getBlocksForLanguage(String lang) {
    if (localizedBlocks.containsKey(lang) && localizedBlocks[lang]!.isNotEmpty) {
      return localizedBlocks[lang]!;
    }
    // Fallback to Gujarati if available, else English, else Hindi, else first non-empty
    if (localizedBlocks.containsKey('gu') && localizedBlocks['gu']!.isNotEmpty) {
      return localizedBlocks['gu']!;
    }
    if (localizedBlocks.containsKey('en') && localizedBlocks['en']!.isNotEmpty) {
      return localizedBlocks['en']!;
    }
    if (localizedBlocks.containsKey('hi') && localizedBlocks['hi']!.isNotEmpty) {
      return localizedBlocks['hi']!;
    }
    for (final list in localizedBlocks.values) {
      if (list.isNotEmpty) return list;
    }
    return [];
  }

  factory KathaSegment.fromJson(Map<String, dynamic> json) {
    final Map<String, List<KathaContentBlock>> blocksMap = {};

    // 1. Check if localizedBlocks / localized_blocks is provided (multilingual)
    final rawLocMap = (json['localizedBlocks'] ?? json['localized_blocks']);
    if (rawLocMap is Map) {
      for (final entry in rawLocMap.entries) {
        if (entry.value is List) {
          final list = (entry.value as List)
              .map((b) => KathaContentBlock.fromJson(b as Map<String, dynamic>))
              .toList();
          blocksMap[entry.key.toString()] = list;
        }
      }
    }
    // 2. Check if single 'blocks' list is provided
    if (json['blocks'] is List) {
      final lang = (json['lang'] ?? json['language_code'] ?? json['languageCode']) as String? ?? 'en';
      final list = (json['blocks'] as List)
          .map((b) => KathaContentBlock.fromJson(b as Map<String, dynamic>))
          .toList();
      // If language not already present or needs override, set it
      if (!blocksMap.containsKey(lang) || blocksMap[lang]!.isEmpty) {
        blocksMap[lang] = list;
      }
    }

    final rawSources = (json['sources'] ?? json['source_list']) as List<dynamic>? ?? [];
    final sources = rawSources
        .map((s) => KathaSource.fromJson(s as Map<String, dynamic>))
        .toList();

    final fallbackTitle = (json['titleEn'] ?? json['title_en'] ?? json['title']) as String?;

    return KathaSegment(
      id: (json['id'] ?? json['_id']) as String? ?? '',
      storyId: (json['storyId'] ?? json['story_id']) as String? ?? '',
      canonicalSegmentKey: (json['canonicalSegmentKey'] ?? json['canonical_segment_key']) as String? ?? '',
      displayOrder: ((json['displayOrder'] ?? json['display_order']) as num?)?.toInt() ?? 1,
      titleEn: (json['titleEn'] ?? json['title_en']) as String? ?? fallbackTitle,
      titleGu: (json['titleGu'] ?? json['title_gu']) as String? ?? fallbackTitle,
      titleHi: (json['titleHi'] ?? json['title_hi']) as String? ?? fallbackTitle,
      localizedBlocks: blocksMap,
      sources: sources,
      status: (json['status'] == 'draft') ? KathaContentStatus.draft : KathaContentStatus.published,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> rawBlocks = {};
    for (final entry in localizedBlocks.entries) {
      rawBlocks[entry.key] = entry.value.map((b) => b.toJson()).toList();
    }

    return {
      'id': id,
      'storyId': storyId,
      'canonicalSegmentKey': canonicalSegmentKey,
      'displayOrder': displayOrder,
      if (titleEn != null) 'titleEn': titleEn,
      if (titleGu != null) 'titleGu': titleGu,
      if (titleHi != null) 'titleHi': titleHi,
      'localizedBlocks': rawBlocks,
      'sources': sources.map((s) => s.toJson()).toList(),
      'status': status.name,
    };
  }

  /// Automatically splits a monolithic segment into discrete, bite-sized narrative
  /// scene segments (Introduction, Turning Point, Climax & Moral) for the vertical Reels reader.
  List<KathaSegment> splitIntoScenes({
    String? storyTitleEn,
    String? storyTitleGu,
    String? storyTitleHi,
  }) {
    // Find representative language list to inspect structure
    final repBlocks = localizedBlocks['gu'] ??
        localizedBlocks['en'] ??
        (localizedBlocks.values.isNotEmpty ? localizedBlocks.values.first : []);

    if (repBlocks.isEmpty) return [this];

    final illusIndices = <int>[];
    for (int i = 0; i < repBlocks.length; i++) {
      if (repBlocks[i].type == ContentBlockType.illustration) {
        illusIndices.add(i);
      }
    }

    // If there are fewer than 2 illustrations and 4 or fewer blocks, it's already a single compact scene
    if (illusIndices.length < 2 && repBlocks.length <= 4) {
      return [this];
    }

    // Determine split boundaries
    final splits = <List<int>>[];
    if (illusIndices.length >= 3) {
      splits.add([0, illusIndices[0] + 1]);
      splits.add([illusIndices[0] + 1, illusIndices[1] + 1]);
      splits.add([illusIndices[1] + 1, repBlocks.length]);
    } else if (illusIndices.length == 2) {
      splits.add([0, illusIndices[0] + 1]);
      splits.add([illusIndices[0] + 1, repBlocks.length]);
    } else {
      // Chunk by paragraphs into 3 scenes
      final total = repBlocks.length;
      final chunk = (total / 3).ceil().clamp(1, total);
      splits.add([0, chunk]);
      splits.add([chunk, (chunk * 2).clamp(0, total)]);
      if (chunk * 2 < total) {
        splits.add([chunk * 2, total]);
      }
    }

    final scenes = <KathaSegment>[];
    for (int i = 0; i < splits.length; i++) {
      final start = splits[i][0];
      final end = splits[i][1];
      if (start >= end) continue;

      final sNum = i + 1;

      final Map<String, List<KathaContentBlock>> sceneBlocks = {};
      for (final entry in localizedBlocks.entries) {
        final list = entry.value;
        final s = start.clamp(0, list.length);
        final e = end.clamp(s, list.length);
        sceneBlocks[entry.key] = list.sublist(s, e);
      }

      final baseEn = titleEn ?? storyTitleEn;
      final baseGu = titleGu ?? storyTitleGu;
      final baseHi = titleHi ?? storyTitleHi;

      scenes.add(
        KathaSegment(
          id: '${id}_scene_$sNum',
          storyId: storyId,
          canonicalSegmentKey: '$canonicalSegmentKey.part_$sNum',
          displayOrder: sNum,
          titleEn: baseEn,
          titleGu: baseGu,
          titleHi: baseHi,
          localizedBlocks: sceneBlocks,
          sources: sources,
          status: status,
        ),
      );
    }

    return scenes.isNotEmpty ? scenes : [this];
  }

  @override
  List<Object?> get props => [
        id,
        storyId,
        canonicalSegmentKey,
        displayOrder,
        titleEn,
        titleGu,
        titleHi,
        localizedBlocks,
        sources,
        status,
      ];
}
