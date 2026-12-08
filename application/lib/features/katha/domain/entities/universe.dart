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
  final Map<String, dynamic>? images;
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
    this.images,
    required this.displayOrder,
    this.status = KathaContentStatus.published,
    this.storiesCount = 0,
  });

  String getTitle(String lang) {
    if (lang == 'gu') return titleGu.isNotEmpty ? titleGu : (titleEn.isNotEmpty ? titleEn : titleHi);
    if (lang == 'hi') return titleHi.isNotEmpty ? titleHi : (titleEn.isNotEmpty ? titleEn : titleGu);
    if (lang == 'en') return titleEn.isNotEmpty ? titleEn : (titleGu.isNotEmpty ? titleGu : titleHi);
    return titleHi.isNotEmpty ? titleHi : (titleGu.isNotEmpty ? titleGu : titleEn);
  }

  /// The title without a trailing explanation in brackets, for cards and chips.
  String getShortTitle(String lang) => shorten(getTitle(lang));

  static String shorten(String title) =>
      title.replaceFirst(RegExp(r'\s*\([^()]*\)\s*$'), '');

  String getShortDescription(String lang) {
    if (lang == 'gu') return shortDescriptionGu.isNotEmpty ? shortDescriptionGu : (shortDescriptionEn.isNotEmpty ? shortDescriptionEn : shortDescriptionHi);
    if (lang == 'hi') return shortDescriptionHi.isNotEmpty ? shortDescriptionHi : (shortDescriptionEn.isNotEmpty ? shortDescriptionEn : shortDescriptionGu);
    if (lang == 'en') return shortDescriptionEn.isNotEmpty ? shortDescriptionEn : (shortDescriptionGu.isNotEmpty ? shortDescriptionGu : shortDescriptionHi);
    return shortDescriptionHi.isNotEmpty ? shortDescriptionHi : (shortDescriptionGu.isNotEmpty ? shortDescriptionGu : shortDescriptionEn);
  }

  String getLongDescription(String lang) {
    final gu = longDescriptionGu ?? shortDescriptionGu;
    final hi = longDescriptionHi ?? shortDescriptionHi;
    final en = longDescriptionEn ?? shortDescriptionEn;
    if (lang == 'gu') return gu.isNotEmpty ? gu : (en.isNotEmpty ? en : hi);
    if (lang == 'hi') return hi.isNotEmpty ? hi : (en.isNotEmpty ? en : gu);
    if (lang == 'en') return en.isNotEmpty ? en : (gu.isNotEmpty ? gu : hi);
    return hi.isNotEmpty ? hi : (gu.isNotEmpty ? gu : en);
  }

  factory KathaUniverse.fromJson(Map<String, dynamic> json) {
    final fallbackTitle = (json['titleEn'] ?? json['title_en'] ?? json['title']) as String? ?? '';
    final fallbackDesc = (json['shortDescriptionEn'] ?? json['short_description_en'] ?? json['shortDescription'] ?? json['short_description'] ?? json['description']) as String? ?? '';

    return KathaUniverse(
      id: (json['id'] ?? json['_id']) as String? ?? '',
      slug: (json['slug']) as String? ?? '',
      titleEn: (json['titleEn'] ?? json['title_en'] ?? json['title']) as String? ?? fallbackTitle,
      titleGu: (json['titleGu'] ?? json['title_gu']) as String? ?? fallbackTitle,
      titleHi: (json['titleHi'] ?? json['title_hi']) as String? ?? fallbackTitle,
      shortDescriptionEn: (json['shortDescriptionEn'] ?? json['short_description_en'] ?? json['shortDescription'] ?? json['short_description']) as String? ?? fallbackDesc,
      shortDescriptionGu: (json['shortDescriptionGu'] ?? json['short_description_gu']) as String? ?? fallbackDesc,
      shortDescriptionHi: (json['shortDescriptionHi'] ?? json['short_description_hi']) as String? ?? fallbackDesc,
      longDescriptionEn: (json['longDescriptionEn'] ?? json['long_description_en'] ?? json['longDescription'] ?? json['long_description']) as String?,
      longDescriptionGu: (json['longDescriptionGu'] ?? json['long_description_gu']) as String?,
      longDescriptionHi: (json['longDescriptionHi'] ?? json['long_description_hi']) as String?,
      coverAssetUrl: (json['coverAssetUrl'] ?? json['cover_asset_url'] ?? json['coverUrl'] ?? json['cover_url'] ?? json['assetPath'] ?? json['asset_path']) as String? ?? '',
      images: json['images'] as Map<String, dynamic>?,
      displayOrder: ((json['displayOrder'] ?? json['display_order']) as num?)?.toInt() ?? 0,
      status: (json['status'] == 'draft') ? KathaContentStatus.draft : KathaContentStatus.published,
      storiesCount: ((json['storiesCount'] ?? json['stories_count']) as num?)?.toInt() ?? 0,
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
      if (images != null) 'images': images,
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
        images,
        displayOrder,
        status,
        storiesCount,
      ];
}
