import 'package:equatable/equatable.dart';

enum ContentBlockType { paragraph, heading, illustration, quote }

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
    this.images,
  });

  /// Helper getters for responsive image variants
  String? get fullWebp => images?['fullWebp'] as String? ?? assetUrl;
  String? get thumbWebp => images?['thumbWebp'] as String?;
  String? get fullJpg => images?['fullJpg'] as String?;
  String? get lqip => images?['lqip'] as String?;

  factory KathaContentBlock.fromJson(Map<String, dynamic> json) {
    ContentBlockType type = ContentBlockType.paragraph;
    final typeStr = json['type'] as String? ?? 'paragraph';
    switch (typeStr) {
      case 'heading':
        type = ContentBlockType.heading;
        break;
      case 'illustration':
        type = ContentBlockType.illustration;
        break;
      case 'quote':
        type = ContentBlockType.quote;
        break;
      default:
        type = ContentBlockType.paragraph;
    }

    return KathaContentBlock(
      id: json['id'] as String? ?? '',
      type: type,
      text: json['text'] as String?,
      assetId: json['assetId'] as String?,
      assetUrl: json['assetUrl'] as String?,
      audioUrl: json['audioUrl'] as String?,
      altText: json['altText'] as String?,
      caption: json['caption'] as String?,
      attribution: json['attribution'] as String?,
      images: json['images'] as Map<String, dynamic>?,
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
        images,
      ];
}
