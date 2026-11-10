import 'package:equatable/equatable.dart';
import 'source.dart';
import 'universe.dart';

class KathaStory extends Equatable {
  final String id;
  final String universeId;
  final String slug;
  final String titleEn;
  final String titleGu;
  final String titleHi;
  final String introductionEn;
  final String introductionGu;
  final String introductionHi;
  final String retellingNoteEn;
  final String retellingNoteGu;
  final String retellingNoteHi;
  final String coverAssetUrl;
  final int displayOrder;
  final KathaContentStatus status;
  final int contentVersion;
  final int totalSegments;
  final List<KathaSource> sources;

  const KathaStory({
    required this.id,
    required this.universeId,
    required this.slug,
    required this.titleEn,
    required this.titleGu,
    required this.titleHi,
    required this.introductionEn,
    required this.introductionGu,
    required this.introductionHi,
    required this.retellingNoteEn,
    required this.retellingNoteGu,
    required this.retellingNoteHi,
    required this.coverAssetUrl,
    required this.displayOrder,
    this.status = KathaContentStatus.published,
    this.contentVersion = 1,
    this.totalSegments = 1,
    this.sources = const [],
  });

  String getTitle(String lang) {
    if (lang == 'gu') return titleGu;
    if (lang == 'hi') return titleHi;
    return titleEn;
  }

  String getIntroduction(String lang) {
    if (lang == 'gu') return introductionGu;
    if (lang == 'hi') return introductionHi;
    return introductionEn;
  }

  String getRetellingNote(String lang) {
    if (lang == 'gu') return retellingNoteGu;
    if (lang == 'hi') return retellingNoteHi;
    return retellingNoteEn;
  }

  factory KathaStory.fromJson(Map<String, dynamic> json) {
    final rawSources = json['sources'] as List<dynamic>? ?? [];
    final sources = rawSources
        .map((s) => KathaSource.fromJson(s as Map<String, dynamic>))
        .toList();

    return KathaStory(
      id: (json['id'] ?? json['_id']) as String? ?? '',
      universeId: json['universeId'] as String? ?? 'u-ancient-wisdom',
      slug: json['slug'] as String? ?? '',
      titleEn: json['titleEn'] as String? ?? '',
      titleGu: json['titleGu'] as String? ?? '',
      titleHi: json['titleHi'] as String? ?? '',
      introductionEn: json['introductionEn'] as String? ?? '',
      introductionGu: json['introductionGu'] as String? ?? '',
      introductionHi: json['introductionHi'] as String? ?? '',
      retellingNoteEn: json['retellingNoteEn'] as String? ?? '',
      retellingNoteGu: json['retellingNoteGu'] as String? ?? '',
      retellingNoteHi: json['retellingNoteHi'] as String? ?? '',
      coverAssetUrl: json['coverAssetUrl'] as String? ?? '',
      displayOrder: (json['displayOrder'] as num?)?.toInt() ?? 0,
      status: (json['status'] == 'draft') ? KathaContentStatus.draft : KathaContentStatus.published,
      contentVersion: (json['contentVersion'] as num?)?.toInt() ?? 1,
      totalSegments: (json['totalSegments'] as num?)?.toInt() ?? 1,
      sources: sources,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'universeId': universeId,
      'slug': slug,
      'titleEn': titleEn,
      'titleGu': titleGu,
      'titleHi': titleHi,
      'introductionEn': introductionEn,
      'introductionGu': introductionGu,
      'introductionHi': introductionHi,
      'retellingNoteEn': retellingNoteEn,
      'retellingNoteGu': retellingNoteGu,
      'retellingNoteHi': retellingNoteHi,
      'coverAssetUrl': coverAssetUrl,
      'displayOrder': displayOrder,
      'status': status.name,
      'contentVersion': contentVersion,
      'totalSegments': totalSegments,
      'sources': sources.map((s) => s.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => [
        id,
        universeId,
        slug,
        titleEn,
        titleGu,
        titleHi,
        introductionEn,
        introductionGu,
        introductionHi,
        retellingNoteEn,
        retellingNoteGu,
        retellingNoteHi,
        coverAssetUrl,
        displayOrder,
        status,
        contentVersion,
        totalSegments,
        sources,
      ];
}
