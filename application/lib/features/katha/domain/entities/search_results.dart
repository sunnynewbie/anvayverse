import 'story.dart';

/// A line or lesson that matched a search.
class KathaQuote {
  const KathaQuote({
    required this.storyId,
    required this.segmentId,
    required this.text,
    this.sceneNumber,
    this.isLesson = false,
  });

  final String storyId;
  final String segmentId;
  final String text;

  /// Null from a server that does not send it.
  final int? sceneNumber;
  final bool isLesson;

  factory KathaQuote.fromJson(Map<String, dynamic> json) => KathaQuote(
        storyId: json['storyId'] as String? ?? '',
        segmentId: json['segmentId'] as String? ?? '',
        text: json['text'] as String? ?? '',
        sceneNumber: (json['sceneNumber'] as num?)?.toInt(),
        isLesson: json['isLesson'] == true || json['type'] == 'moral',
      );
}

class KathaSearchResults {
  const KathaSearchResults({
    this.stories = const [],
    this.quotes = const [],
    this.sceneMatches = const {},
    this.alsoMatched = const [],
  });

  final List<KathaStory> stories;
  final List<KathaQuote> quotes;

  /// The first matching scene of each story, by story id.
  final Map<String, int> sceneMatches;

  /// Spellings in other scripts that found something too.
  final List<String> alsoMatched;

  bool get isEmpty => stories.isEmpty && quotes.isEmpty;

  /// These results followed by whatever [other] adds to them.
  KathaSearchResults merge(KathaSearchResults other, String spelling) {
    if (other.isEmpty) return this;
    final storyIds = {for (final s in stories) s.id};
    final lines = {for (final q in quotes) (q.segmentId, q.text)};
    return KathaSearchResults(
      stories: [...stories, ...other.stories.where((s) => !storyIds.contains(s.id))],
      quotes: [
        ...quotes,
        ...other.quotes.where((q) => !lines.contains((q.segmentId, q.text))),
      ],
      sceneMatches: {...other.sceneMatches, ...sceneMatches},
      alsoMatched: [...alsoMatched, spelling],
    );
  }
}
