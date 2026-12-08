import 'content_block.dart';
import 'segment.dart';
import 'story.dart';

/// The picture for a scene: its own illustration, else one from another
/// language, else the story cover.
({String? url, Map<String, dynamic>? images, String? alt}) sceneArt(
  KathaStory story,
  KathaSegment? segment,
  String languageCode,
) {
  if (segment != null) {
    final blocks = [
      ...segment.getBlocksForLanguage(languageCode),
      ...segment.localizedBlocks.values.expand((list) => list),
    ];
    for (final block in blocks) {
      if (block.type == ContentBlockType.illustration) {
        return (
          url: block.fullWebp ?? block.assetUrl,
          images: block.images,
          alt: block.altText,
        );
      }
    }
  }
  return (
    url: story.images?['fullWebp'] as String? ?? story.coverAssetUrl,
    images: story.images,
    alt: story.getTitle(languageCode),
  );
}

/// A scene title without the story title some of them repeat in front of it.
String sceneTitle(KathaStory story, KathaSegment segment, String languageCode) {
  final title = segment.getTitle(languageCode)?.trim() ?? '';
  final storyTitle = story.getTitle(languageCode);
  if (title.isEmpty) return storyTitle;
  if (title.length > storyTitle.length && title.startsWith(storyTitle)) {
    final rest = title
        .substring(storyTitle.length)
        .replaceFirst(RegExp(r'^\s*[—–:-]\s*'), '');
    if (rest.isNotEmpty) return rest;
  }
  return title;
}

/// The story's moral: a `moral` block, else the quote that closes the last
/// scene.
KathaContentBlock? lessonBlock(List<KathaSegment> segments, String languageCode) {
  if (segments.isEmpty) return null;
  for (final segment in segments) {
    for (final block in segment.getBlocksForLanguage(languageCode)) {
      if (block.type == ContentBlockType.moral) return block;
    }
  }
  return segments.last
      .getBlocksForLanguage(languageCode)
      .where((b) => b.type == ContentBlockType.quote)
      .lastOrNull;
}
