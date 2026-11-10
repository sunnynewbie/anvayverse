import 'package:equatable/equatable.dart';

enum KathaContentStatus { draft, published, unavailable, archived }

class KathaUniverse extends Equatable {
  final String id;
  final String slug;
  final String titleEn;
  final String titleGu;
  final String titleHi;
  final String shortDescriptionEn;
  final String shortDescriptionGu;
  final String shortDescriptionHi;
  final String? longDescriptionEn;
  final String? longDescriptionGu;
  final String? longDescriptionHi;
  final String coverAssetUrl;
  final int displayOrder;
  final KathaContentStatus status;
  final int storiesCount;

  const KathaUniverse({
    required this.id,
    required this.slug,
    required this.titleEn,
    required this.titleGu,
    required this.titleHi,
    required this.shortDescriptionEn,
    required this.shortDescriptionGu,
    required this.shortDescriptionHi,
    this.longDescriptionEn,
    this.longDescriptionGu,
    this.longDescriptionHi,
    required this.coverAssetUrl,
    required this.displayOrder,
    this.status = KathaContentStatus.published,
    this.storiesCount = 0,
  });

  String getTitle(String lang) {
    if (lang == 'gu') return titleGu;
    if (lang == 'hi') return titleHi;
    return titleEn;
  }

  String getShortDescription(String lang) {
    if (lang == 'gu') return shortDescriptionGu;
    if (lang == 'hi') return shortDescriptionHi;
    return shortDescriptionEn;
  }

  String getLongDescription(String lang) {
    if (lang == 'gu') return longDescriptionGu ?? shortDescriptionGu;
    if (lang == 'hi') return longDescriptionHi ?? shortDescriptionHi;
    return longDescriptionEn ?? shortDescriptionEn;
  }

  factory KathaUniverse.fromJson(Map<String, dynamic> json) {
    return KathaUniverse(
      id: (json['id'] ?? json['_id']) as String? ?? '',
      slug: json['slug'] as String? ?? '',
      titleEn: json['titleEn'] as String? ?? '',
      titleGu: json['titleGu'] as String? ?? '',
      titleHi: json['titleHi'] as String? ?? '',
      shortDescriptionEn: json['shortDescriptionEn'] as String? ?? '',
      shortDescriptionGu: json['shortDescriptionGu'] as String? ?? '',
      shortDescriptionHi: json['shortDescriptionHi'] as String? ?? '',
      longDescriptionEn: json['longDescriptionEn'] as String?,
      longDescriptionGu: json['longDescriptionGu'] as String?,
      longDescriptionHi: json['longDescriptionHi'] as String?,
      coverAssetUrl: json['coverAssetUrl'] as String? ?? '',
      displayOrder: (json['displayOrder'] as num?)?.toInt() ?? 0,
      status: (json['status'] == 'draft') ? KathaContentStatus.draft : KathaContentStatus.published,
      storiesCount: (json['storiesCount'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'slug': slug,
      'titleEn': titleEn,
      'titleGu': titleGu,
      'titleHi': titleHi,
      'shortDescriptionEn': shortDescriptionEn,
      'shortDescriptionGu': shortDescriptionGu,
      'shortDescriptionHi': shortDescriptionHi,
      if (longDescriptionEn != null) 'longDescriptionEn': longDescriptionEn,
      if (longDescriptionGu != null) 'longDescriptionGu': longDescriptionGu,
      if (longDescriptionHi != null) 'longDescriptionHi': longDescriptionHi,
      'coverAssetUrl': coverAssetUrl,
      'displayOrder': displayOrder,
      'status': status.name,
      'storiesCount': storiesCount,
    };
  }

  @override
  List<Object?> get props => [
        id,
        slug,
        titleEn,
        titleGu,
        titleHi,
        shortDescriptionEn,
        shortDescriptionGu,
        shortDescriptionHi,
        coverAssetUrl,
        displayOrder,
        status,
        storiesCount,
      ];
}
