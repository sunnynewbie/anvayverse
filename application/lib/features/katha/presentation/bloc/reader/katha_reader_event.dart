import 'package:equatable/equatable.dart';
import '../../../domain/entities/reader_prefs.dart';
import '../../../domain/entities/story.dart';

abstract class KathaReaderEvent extends Equatable {
  const KathaReaderEvent();

  @override
  List<Object?> get props => [];
}

class StartStoryReaderEvent extends KathaReaderEvent {
  final String storyId;
  final String languageCode;
  final KathaStory? initialStory;

  /// The scene to open on, instead of where the reader last was.
  final String? segmentId;

  const StartStoryReaderEvent({
    this.segmentId,
    required this.storyId,
    required this.languageCode,
    this.initialStory,
  });

  @override
  List<Object?> get props => [storyId, languageCode, initialStory, segmentId];
}

class ChangeReaderLanguageEvent extends KathaReaderEvent {
  final String languageCode;

  const ChangeReaderLanguageEvent(this.languageCode);

  @override
  List<Object?> get props => [languageCode];
}

class StepReaderFontSizeEvent extends KathaReaderEvent {
  final double delta; // e.g. +1.0 or -1.0

  const StepReaderFontSizeEvent(this.delta);

  @override
  List<Object?> get props => [delta];
}

class UpdateReaderPrefsEvent extends KathaReaderEvent {
  final KathaReaderPrefs prefs;

  const UpdateReaderPrefsEvent(this.prefs);

  @override
  List<Object?> get props => [prefs];
}

class UpdateVisibleSegmentEvent extends KathaReaderEvent {
  final int segmentIndex;

  const UpdateVisibleSegmentEvent(this.segmentIndex);

  @override
  List<Object?> get props => [segmentIndex];
}

/// The reader has shown the end of the story.
class CompleteStoryReaderEvent extends KathaReaderEvent {
  const CompleteStoryReaderEvent();

  @override
  List<Object?> get props => [];
}

class BookmarkCurrentSegmentEvent extends KathaReaderEvent {
  final String segmentId;

  const BookmarkCurrentSegmentEvent(this.segmentId);

  @override
  List<Object?> get props => [segmentId];
}
