import 'package:equatable/equatable.dart';
import '../../../domain/entities/reader_prefs.dart';
import '../../../domain/entities/segment.dart';
import '../../../domain/entities/story.dart';
import '../../../domain/entities/universe.dart';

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
  final KathaReaderPrefs prefs;
  final int currentSegmentIndex;
  final Set<String> bookmarkedSegmentIds;
  final KathaStory? nextStory;
  final String? universeTitle;
  final KathaUniverse? universe;

  const KathaReaderLoaded({
    required this.story,
    required this.segments,
    required this.activeLanguage,
    this.prefs = const KathaReaderPrefs(),
    this.currentSegmentIndex = 0,
    this.bookmarkedSegmentIds = const {},
    this.nextStory,
    this.universeTitle,
    this.universe,
  });

  double get fontSize => prefs.fontSize;

  KathaReaderLoaded copyWith({
    KathaStory? story,
    List<KathaSegment>? segments,
    String? activeLanguage,
    KathaReaderPrefs? prefs,
    int? currentSegmentIndex,
    Set<String>? bookmarkedSegmentIds,
    KathaStory? nextStory,
    bool clearNextStory = false,
    String? universeTitle,
    KathaUniverse? universe,
  }) {
    return KathaReaderLoaded(
      story: story ?? this.story,
      segments: segments ?? this.segments,
      activeLanguage: activeLanguage ?? this.activeLanguage,
      prefs: prefs ?? this.prefs,
      currentSegmentIndex: currentSegmentIndex ?? this.currentSegmentIndex,
      bookmarkedSegmentIds: bookmarkedSegmentIds ?? this.bookmarkedSegmentIds,
      nextStory: clearNextStory ? null : (nextStory ?? this.nextStory),
      universeTitle: universeTitle ?? this.universeTitle,
      universe: universe ?? this.universe,
    );
  }

  @override
  List<Object?> get props => [
        story,
        segments,
        activeLanguage,
        prefs,
        currentSegmentIndex,
        bookmarkedSegmentIds,
        nextStory,
        universeTitle,
        universe,
      ];
}

class KathaReaderError extends KathaReaderState {
  final String message;

  const KathaReaderError(this.message);

  @override
  List<Object?> get props => [message];
}
