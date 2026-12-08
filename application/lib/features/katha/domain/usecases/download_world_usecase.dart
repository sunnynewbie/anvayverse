import 'package:shared_preferences/shared_preferences.dart';

import '../entities/scene_helpers.dart';
import '../repositories/katha_repository.dart';

/// A picture a story needs, as the image widget would ask for it.
typedef KathaPicture = ({String? url, Map<String, dynamic>? images, int version});

/// Fills the offline cache with every story of a world in one language, and
/// remembers which worlds that has been done for.
class DownloadWorldUseCase {
  DownloadWorldUseCase(this.repository, {required this.savePicture});

  static const _key = 'katha_downloaded_worlds';

  /// The most the server returns in one page.
  static const _everyStory = 100;

  final KathaRepository repository;

  /// Puts a picture in the image cache; a missing picture is not a failure.
  final Future<void> Function(KathaPicture picture) savePicture;

  static Future<Set<String>> downloaded(String languageCode) async {
    final prefs = await SharedPreferences.getInstance();
    final suffix = ':$languageCode';
    return {
      for (final entry in prefs.getStringList(_key) ?? const <String>[])
        if (entry.endsWith(suffix)) entry.substring(0, entry.length - suffix.length),
    };
  }

  /// False when the text of some story could not be fetched.
  Future<bool> call(
    String universeId,
    String languageCode, {
    void Function(int done, int total)? onProgress,
  }) async {
    final stories = (await repository.getStories(universeId, page: 1, limit: _everyStory))
        .dataOrNull;
    if (stories == null || stories.isEmpty) return false;

    for (final (i, listed) in stories.indexed) {
      onProgress?.call(i, stories.length);
      final story = (await repository.getStory(listed.id)).dataOrNull;
      final scenes = (await repository.getStoryFeed(listed.id, languageCode: languageCode))
          .dataOrNull;
      if (story == null || scenes == null) return false;
      await savePicture(
        (url: story.coverAssetUrl, images: story.images, version: story.contentVersion),
      );
      for (final scene in scenes) {
        final art = sceneArt(story, scene, languageCode);
        await savePicture(
          (url: art.url, images: art.images, version: story.contentVersion),
        );
      }
    }
    onProgress?.call(stories.length, stories.length);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _key,
      {...?prefs.getStringList(_key), '$universeId:$languageCode'}.toList(),
    );
    return true;
  }
}
