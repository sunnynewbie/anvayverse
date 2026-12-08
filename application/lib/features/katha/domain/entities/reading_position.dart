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
  });

  double get progress => totalSegments > 0 ? (segmentIndex + 1) / totalSegments : 0.0;

  /// Reaching the last scene counts as having read the story.
  bool get isFinished => segmentIndex + 1 >= totalSegments;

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
      ];
}
