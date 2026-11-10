import 'package:equatable/equatable.dart';
import '../../../domain/entities/bookmark.dart';

abstract class KathaBookmarkEvent extends Equatable {
  const KathaBookmarkEvent();

  @override
  List<Object?> get props => [];
}

class LoadKathaBookmarksEvent extends KathaBookmarkEvent {
  const LoadKathaBookmarksEvent();
}

class AddKathaBookmarkEvent extends KathaBookmarkEvent {
  final KathaBookmark bookmark;

  const AddKathaBookmarkEvent(this.bookmark);

  @override
  List<Object?> get props => [bookmark];
}

class RemoveKathaBookmarkEvent extends KathaBookmarkEvent {
  final String bookmarkId;

  const RemoveKathaBookmarkEvent(this.bookmarkId);

  @override
  List<Object?> get props => [bookmarkId];
}
