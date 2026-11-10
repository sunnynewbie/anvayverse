import 'package:equatable/equatable.dart';
import '../../../domain/entities/segment.dart';
import '../../../domain/entities/story.dart';

abstract class KathaReaderState extends Equatable {
  const KathaReaderState();

  @override
  List<Object?> get props => [];
}

class KathaReaderInitial extends KathaReaderState {
  const KathaReaderInitial();
}

class KathaReaderLoading extends KathaReaderState {
  const KathaReaderLoading();
}

class KathaReaderLoaded extends KathaReaderState {
  final KathaStory story;
  final List<KathaSegment> segments;
  final String activeLanguage;
  final double fontSize;
  final int currentSegmentIndex;
  final Set<String> bookmarkedSegmentIds;

  const KathaReaderLoaded({
    required this.story,
    required this.segments,
    required this.activeLanguage,
    this.fontSize = 18.0,
    this.currentSegmentIndex = 0,
    this.bookmarkedSegmentIds = const {},
  });

  KathaReaderLoaded copyWith({
    KathaStory? story,
    List<KathaSegment>? segments,
    String? activeLanguage,
    double? fontSize,
    int? currentSegmentIndex,
    Set<String>? bookmarkedSegmentIds,
  }) {
    return KathaReaderLoaded(
      story: story ?? this.story,
      segments: segments ?? this.segments,
      activeLanguage: activeLanguage ?? this.activeLanguage,
      fontSize: fontSize ?? this.fontSize,
      currentSegmentIndex: currentSegmentIndex ?? this.currentSegmentIndex,
      bookmarkedSegmentIds: bookmarkedSegmentIds ?? this.bookmarkedSegmentIds,
    );
  }

  @override
  List<Object?> get props => [
        story,
        segments,
        activeLanguage,
        fontSize,
        currentSegmentIndex,
        bookmarkedSegmentIds,
      ];
}

class KathaReaderError extends KathaReaderState {
  final String message;

  const KathaReaderError(this.message);

  @override
  List<Object?> get props => [message];
}
