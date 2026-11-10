import 'package:equatable/equatable.dart';

abstract class KathaReaderEvent extends Equatable {
  const KathaReaderEvent();

  @override
  List<Object?> get props => [];
}

class StartStoryReaderEvent extends KathaReaderEvent {
  final String storyId;
  final String languageCode;

  const StartStoryReaderEvent({
    required this.storyId,
    required this.languageCode,
  });

  @override
  List<Object?> get props => [storyId, languageCode];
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

class UpdateVisibleSegmentEvent extends KathaReaderEvent {
  final int segmentIndex;

  const UpdateVisibleSegmentEvent(this.segmentIndex);

  @override
  List<Object?> get props => [segmentIndex];
}

class BookmarkCurrentSegmentEvent extends KathaReaderEvent {
  final String segmentId;

  const BookmarkCurrentSegmentEvent(this.segmentId);

  @override
  List<Object?> get props => [segmentId];
}
