import 'package:equatable/equatable.dart';

enum ContentBlockType {
  paragraph,
  heading,
  illustration,
  quote,
  dialogue,
  moral,
  verse;

  /// Types set apart from the running text.
  bool get isCallout =>
      this == quote || this == dialogue || this == moral || this == verse;
}

class KathaContentBlock extends Equatable {
  final String id;
  final ContentBlockType type;
  final String? text;
  final String? assetId;
  final String? assetUrl;
  final String? audioUrl;
  final String? altText;
  final String? caption;
  final String? attribution;

  /// Who is talking, for a [ContentBlockType.dialogue] block.
  final String? speaker;
  final Map<String, dynamic>? images;

  const KathaContentBlock({
    required this.id,
    required this.type,
    this.text,
    this.assetId,
    this.assetUrl,
    this.audioUrl,
    this.altText,
    this.caption,
    this.attribution,
    this.speaker,
    this.images,
  });

  /// Helper getters for responsive image variants
  String? get fullWebp =>
      (images?['fullWebp'] ?? images?['full_webp']) as String? ?? assetUrl;
  String? get thumbWebp =>
      (images?['thumbWebp'] ?? images?['thumb_webp']) as String?;
  String? get fullJpg =>
      (images?['fullJpg'] ?? images?['full_jpg'] ?? images?['fullJpeg'] ?? images?['full_jpeg']) as String?;
  String? get lqip =>
      (images?['lqip'] ?? images?['placeholder']) as String?;

  factory KathaContentBlock.fromJson(Map<String, dynamic> json) {
    ContentBlockType type = ContentBlockType.paragraph;
    final typeStr = (json['type'] as String? ?? 'paragraph').toLowerCase();
    switch (typeStr) {
      case 'heading':
        type = ContentBlockType.heading;
        break;
      case 'illustration':
      case 'image':
        type = ContentBlockType.illustration;
        break;
      case 'quote':
        type = ContentBlockType.quote;
        break;
      case 'dialogue':
        type = ContentBlockType.dialogue;
        break;
      case 'moral':
        type = ContentBlockType.moral;
        break;
      case 'verse':
        type = ContentBlockType.verse;
        break;
      default:
        type = ContentBlockType.paragraph;
    }

    Map<String, dynamic>? parsedImages;
    final rawImages = json['images'] ?? json['image_variants'] ?? json['variants'];
    if (rawImages is Map) {
      parsedImages = rawImages.map((k, v) => MapEntry(k.toString(), v));
    }

    final assetUrl = (json['assetUrl'] ??
            json['asset_url'] ??
            json['assetPath'] ??
            json['asset_path'] ??
            json['url'] ??
            parsedImages?['fullWebp'] ??
            parsedImages?['full_webp']) as String?;

    return KathaContentBlock(
      id: json['id'] as String? ?? '',
      type: type,
      text: json['text'] as String?,
      assetId: (json['assetId'] ?? json['asset_id']) as String?,
      assetUrl: assetUrl,
      audioUrl: (json['audioUrl'] ?? json['audio_url']) as String?,
      altText: (json['altText'] ?? json['alt_text']) as String?,
      caption: json['caption'] as String?,
      attribution: (json['attribution'] ?? json['speaker']) as String?,
      speaker: json['speaker'] as String?,
      images: parsedImages,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      if (text != null) 'text': text,
      if (assetId != null) 'assetId': assetId,
      if (assetUrl != null) 'assetUrl': assetUrl,
      if (audioUrl != null) 'audioUrl': audioUrl,
      if (altText != null) 'altText': altText,
      if (caption != null) 'caption': caption,
      if (attribution != null) 'attribution': attribution,
      if (speaker != null) 'speaker': speaker,
      if (images != null) 'images': images,
    };
  }

  @override
  List<Object?> get props => [
        id,
        type,
        text,
        assetId,
        assetUrl,
        audioUrl,
        altText,
        caption,
        attribution,
        speaker,
        images,
      ];
}
