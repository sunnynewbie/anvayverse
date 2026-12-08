import 'package:equatable/equatable.dart';

/// A `lesson` keeps a story's moral in [KathaBookmark.snippet].
enum KathaBookmarkType { story, segment, lesson }

class KathaBookmark extends Equatable {
  final String id;
  final KathaBookmarkType type;
  final String storyId;
  final String storyTitle;
  final String universeId;
  final String? segmentId;
  final String? segmentTitle;
  final String? snippet;
  final DateTime createdAt;

  const KathaBookmark({
    required this.id,
    required this.type,
    required this.storyId,
    required this.storyTitle,
    required this.universeId,
    this.segmentId,
    this.segmentTitle,
    this.snippet,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        type,
        storyId,
        storyTitle,
        universeId,
        segmentId,
        segmentTitle,
        snippet,
        createdAt,
      ];
}
