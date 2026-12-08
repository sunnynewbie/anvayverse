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

  /// Recorded narration by language code.
  final Map<String, dynamic> narration;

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
    this.narration = const {},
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
      // `servedLang` is the language of these blocks; `lang` is only what was
      // asked for, which differs when a translation is missing.
      final lang = (json['servedLang'] ?? json['lang'] ?? json['language_code'] ?? json['languageCode']) as String? ?? 'en';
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
      narration: json['narration'] as Map<String, dynamic>? ?? const {},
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
      if (narration.isNotEmpty) 'narration': narration,
    };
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
        narration,
      ];
}
