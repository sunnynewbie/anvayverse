import 'package:equatable/equatable.dart';

class KathaReadingPosition extends Equatable {
  final String storyId;
  final String storyTitle;
  final String universeId;
  final String universeTitle;
  final String languageCode;
  final String segmentId;
  final String? blockId;
  final int segmentIndex;
  final int totalSegments;
  final double scrollOffset;
  final DateTime updatedAt;

  /// Set once the reader has shown the end of the story. Only that counts as
  /// finishing: landing on the last scene (from a search, say) does not.
  final bool completed;

  const KathaReadingPosition({
    required this.storyId,
    required this.storyTitle,
    required this.universeId,
    required this.universeTitle,
    required this.languageCode,
    required this.segmentId,
    this.blockId,
    required this.segmentIndex,
    required this.totalSegments,
    this.scrollOffset = 0.0,
    required this.updatedAt,
    this.completed = false,
  });

  double get progress => totalSegments > 0 ? (segmentIndex + 1) / totalSegments : 0.0;

  bool get isFinished => completed;

  KathaReadingPosition asCompleted() => KathaReadingPosition(
        storyId: storyId,
        storyTitle: storyTitle,
        universeId: universeId,
        universeTitle: universeTitle,
        languageCode: languageCode,
        segmentId: segmentId,
        blockId: blockId,
        segmentIndex: segmentIndex,
        totalSegments: totalSegments,
        scrollOffset: scrollOffset,
        updatedAt: updatedAt,
        completed: true,
      );

  @override
  List<Object?> get props => [
        storyId,
        storyTitle,
        universeId,
        universeTitle,
        languageCode,
        segmentId,
        blockId,
        segmentIndex,
        totalSegments,
        scrollOffset,
        updatedAt,
        completed,
      ];
}
