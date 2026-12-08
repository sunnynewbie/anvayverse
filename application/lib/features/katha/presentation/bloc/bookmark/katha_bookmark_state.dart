import 'package:equatable/equatable.dart';
import '../../../domain/entities/bookmark.dart';

abstract class KathaBookmarkState extends Equatable {
  const KathaBookmarkState();

  @override
  List<Object?> get props => [];
}

class KathaBookmarkInitial extends KathaBookmarkState {
  const KathaBookmarkInitial();
}

class KathaBookmarkLoading extends KathaBookmarkState {
  const KathaBookmarkLoading();
}

class KathaBookmarkLoaded extends KathaBookmarkState {
  final List<KathaBookmark> storyBookmarks;
  final List<KathaBookmark> segmentBookmarks;

  final List<KathaBookmark> lessonBookmarks;

  const KathaBookmarkLoaded({
    required this.storyBookmarks,
    required this.segmentBookmarks,
    this.lessonBookmarks = const [],
  });

  @override
  List<Object?> get props => [storyBookmarks, segmentBookmarks, lessonBookmarks];
}

class KathaBookmarkError extends KathaBookmarkState {
  final String message;

  const KathaBookmarkError(this.message);

  @override
  List<Object?> get props => [message];
}
