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
    if (lang == 'gu') return titleGu ?? titleEn;
    if (lang == 'hi') return titleHi ?? titleEn;
    return titleEn;
  }

  List<KathaContentBlock> getBlocksForLanguage(String lang) {
    if (localizedBlocks.containsKey(lang)) {
      return localizedBlocks[lang]!;
    }
    // Fallback to English if available, else first available
    if (localizedBlocks.containsKey('en')) {
      return localizedBlocks['en']!;
    }
    return localizedBlocks.values.isNotEmpty ? localizedBlocks.values.first : [];
  }

  factory KathaSegment.fromJson(Map<String, dynamic> json) {
    final Map<String, List<KathaContentBlock>> blocksMap = {};

    // 1. Check if localizedBlocks is provided (multilingual)
    if (json['localizedBlocks'] is Map) {
      final rawMap = json['localizedBlocks'] as Map<String, dynamic>;
      for (final entry in rawMap.entries) {
        if (entry.value is List) {
          final list = (entry.value as List)
              .map((b) => KathaContentBlock.fromJson(b as Map<String, dynamic>))
              .toList();
          blocksMap[entry.key] = list;
        }
      }
    }
    // 2. Check if single 'blocks' list is provided
    else if (json['blocks'] is List) {
      final lang = json['language_code'] as String? ?? 'en';
      final list = (json['blocks'] as List)
          .map((b) => KathaContentBlock.fromJson(b as Map<String, dynamic>))
          .toList();
      blocksMap[lang] = list;
    }

    final rawSources = json['sources'] as List<dynamic>? ?? [];
    final sources = rawSources
        .map((s) => KathaSource.fromJson(s as Map<String, dynamic>))
        .toList();

    return KathaSegment(
      id: (json['id'] ?? json['_id']) as String? ?? '',
      storyId: json['storyId'] as String? ?? '',
      canonicalSegmentKey: json['canonicalSegmentKey'] as String? ?? '',
      displayOrder: (json['displayOrder'] as num?)?.toInt() ?? 1,
      titleEn: json['titleEn'] as String?,
      titleGu: json['titleGu'] as String?,
      titleHi: json['titleHi'] as String?,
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
