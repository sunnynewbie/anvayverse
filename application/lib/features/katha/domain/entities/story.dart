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
  final Map<String, dynamic>? images;
  final int displayOrder;
  final KathaContentStatus status;
  final int contentVersion;
  final int totalSegments;
  final List<KathaSource> sources;

  /// The following story in the same world, if any.
  final String? nextStoryId;
  final int? readingMinutes;
  final List<String> availableLanguages;
  final bool hasNarration;

  /// Riddle and verdict of a Vikram & Betaal tale, keyed by language code.
  final Map<String, String> betaalRiddle;
  final Map<String, String> vikramVerdict;

  /// `{lang: [option, …], answerIndex: n}` when the riddle is multiple choice.
  final Map<String, dynamic>? betaalOptions;

  /// Editorial notes, e.g. `moral_lesson` and `beats`.
  final Map<String, dynamic> fidelityNotes;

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
    this.images,
    required this.displayOrder,
    this.status = KathaContentStatus.published,
    this.contentVersion = 1,
    this.totalSegments = 1,
    this.sources = const [],
    this.nextStoryId,
    this.readingMinutes,
    this.availableLanguages = const [],
    this.hasNarration = false,
    this.betaalRiddle = const {},
    this.vikramVerdict = const {},
    this.betaalOptions,
    this.fidelityNotes = const {},
  });

  String getTitle(String lang) {
    if (lang == 'gu') return titleGu.isNotEmpty ? titleGu : (titleEn.isNotEmpty ? titleEn : titleHi);
    if (lang == 'hi') return titleHi.isNotEmpty ? titleHi : (titleEn.isNotEmpty ? titleEn : titleGu);
    if (lang == 'en') return titleEn.isNotEmpty ? titleEn : (titleGu.isNotEmpty ? titleGu : titleHi);
    // Regional script fallback (sa, mr, etc. prioritize Hindi/Devanagari, then Gujarati, then English)
    return titleHi.isNotEmpty ? titleHi : (titleGu.isNotEmpty ? titleGu : titleEn);
  }

  String getIntroduction(String lang) {
    if (lang == 'gu') return introductionGu.isNotEmpty ? introductionGu : (introductionEn.isNotEmpty ? introductionEn : introductionHi);
    if (lang == 'hi') return introductionHi.isNotEmpty ? introductionHi : (introductionEn.isNotEmpty ? introductionEn : introductionGu);
    if (lang == 'en') return introductionEn.isNotEmpty ? introductionEn : (introductionGu.isNotEmpty ? introductionGu : introductionHi);
    return introductionHi.isNotEmpty ? introductionHi : (introductionGu.isNotEmpty ? introductionGu : introductionEn);
  }

  String getRetellingNote(String lang) {
    if (lang == 'gu') return retellingNoteGu.isNotEmpty ? retellingNoteGu : (retellingNoteEn.isNotEmpty ? retellingNoteEn : retellingNoteHi);
    if (lang == 'hi') return retellingNoteHi.isNotEmpty ? retellingNoteHi : (retellingNoteEn.isNotEmpty ? retellingNoteEn : retellingNoteGu);
    if (lang == 'en') return retellingNoteEn.isNotEmpty ? retellingNoteEn : (retellingNoteGu.isNotEmpty ? retellingNoteGu : retellingNoteHi);
    return retellingNoteHi.isNotEmpty ? retellingNoteHi : (retellingNoteGu.isNotEmpty ? retellingNoteGu : retellingNoteEn);
  }

  factory KathaStory.fromJson(Map<String, dynamic> json) {
    final rawSources = (json['sources'] as List<dynamic>?) ?? [];
    final sources = rawSources
        .map((s) => KathaSource.fromJson(s as Map<String, dynamic>))
        .toList();

    final fallbackTitle = (json['titleEn'] ?? json['title_en'] ?? json['title']) as String? ?? '';
    final fallbackIntro = (json['introductionEn'] ?? json['introduction_en'] ?? json['introduction']) as String? ?? '';
    final fallbackRetelling = (json['retellingNoteEn'] ?? json['retelling_note_en'] ?? json['retellingNote'] ?? json['retelling_note']) as String? ?? '';

    return KathaStory(
      id: (json['id'] ?? json['_id']) as String? ?? '',
      universeId: (json['universeId'] ?? json['universe_id']) as String? ?? 'u-ancient-wisdom',
      slug: (json['slug']) as String? ?? '',
      titleEn: (json['titleEn'] ?? json['title_en'] ?? json['title']) as String? ?? fallbackTitle,
      titleGu: (json['titleGu'] ?? json['title_gu']) as String? ?? fallbackTitle,
      titleHi: (json['titleHi'] ?? json['title_hi']) as String? ?? fallbackTitle,
      introductionEn: (json['introductionEn'] ?? json['introduction_en'] ?? json['introduction']) as String? ?? fallbackIntro,
      introductionGu: (json['introductionGu'] ?? json['introduction_gu']) as String? ?? fallbackIntro,
      introductionHi: (json['introductionHi'] ?? json['introduction_hi']) as String? ?? fallbackIntro,
      retellingNoteEn: (json['retellingNoteEn'] ?? json['retelling_note_en'] ?? json['retellingNote'] ?? json['retelling_note']) as String? ?? fallbackRetelling,
      retellingNoteGu: (json['retellingNoteGu'] ?? json['retelling_note_gu']) as String? ?? fallbackRetelling,
      retellingNoteHi: (json['retellingNoteHi'] ?? json['retelling_note_hi']) as String? ?? fallbackRetelling,
      coverAssetUrl: (json['coverAssetUrl'] ?? json['cover_asset_url'] ?? json['coverUrl'] ?? json['cover_url'] ?? json['assetPath'] ?? json['asset_path']) as String? ?? '',
      images: json['images'] as Map<String, dynamic>?,
      displayOrder: ((json['displayOrder'] ?? json['display_order']) as num?)?.toInt() ?? 0,
      status: (json['status'] == 'draft') ? KathaContentStatus.draft : KathaContentStatus.published,
      contentVersion: ((json['contentVersion'] ?? json['content_version']) as num?)?.toInt() ?? 1,
      totalSegments: ((json['totalSegments'] ?? json['total_segments']) as num?)?.toInt() ?? 1,
      sources: sources,
      nextStoryId: json['nextStoryId'] as String?,
      readingMinutes: (json['readingMinutes'] as num?)?.toInt(),
      availableLanguages:
          (json['availableLanguages'] as List?)?.whereType<String>().toList() ?? const [],
      hasNarration: json['hasNarration'] == true,
      betaalRiddle: _byLanguage(json, 'betaalRiddle'),
      vikramVerdict: _byLanguage(json, 'vikramVerdict'),
      betaalOptions: json['betaalOptions'] as Map<String, dynamic>?,
      fidelityNotes: json['fidelityNotes'] as Map<String, dynamic>? ?? const {},
    );
  }

  /// Collects `<field>En/Gu/Hi` into a map of the ones that are filled in.
  static Map<String, String> _byLanguage(Map<String, dynamic> json, String field) {
    return {
      for (final (lang, suffix) in const [('en', 'En'), ('gu', 'Gu'), ('hi', 'Hi')])
        if (json['$field$suffix'] case final String text when text.isNotEmpty)
          lang: text,
    };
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
      if (images != null) 'images': images,
      'displayOrder': displayOrder,
      'status': status.name,
      'contentVersion': contentVersion,
      'totalSegments': totalSegments,
      'sources': sources.map((s) => s.toJson()).toList(),
      if (nextStoryId != null) 'nextStoryId': nextStoryId,
      if (readingMinutes != null) 'readingMinutes': readingMinutes,
      'availableLanguages': availableLanguages,
      'hasNarration': hasNarration,
      for (final (lang, suffix) in const [('en', 'En'), ('gu', 'Gu'), ('hi', 'Hi')]) ...{
        if (betaalRiddle[lang] != null) 'betaalRiddle$suffix': betaalRiddle[lang],
        if (vikramVerdict[lang] != null) 'vikramVerdict$suffix': vikramVerdict[lang],
      },
      if (betaalOptions != null) 'betaalOptions': betaalOptions,
      'fidelityNotes': fidelityNotes,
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
        images,
        displayOrder,
        status,
        contentVersion,
        totalSegments,
        sources,
        nextStoryId,
        readingMinutes,
        availableLanguages,
        hasNarration,
        betaalRiddle,
        vikramVerdict,
        betaalOptions,
        fidelityNotes,
      ];
}
