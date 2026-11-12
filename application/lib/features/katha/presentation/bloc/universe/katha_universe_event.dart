import 'package:equatable/equatable.dart';

abstract class KathaUniverseEvent extends Equatable {
  const KathaUniverseEvent();

  @override
  List<Object?> get props => [];
}

class LoadKathaUniverseEvent extends KathaUniverseEvent {
  final String universeId;

  const LoadKathaUniverseEvent(this.universeId);

  @override
  List<Object?> get props => [universeId];
}

class LoadMoreKathaStoriesEvent extends KathaUniverseEvent {
  final String universeId;

  const LoadMoreKathaStoriesEvent(this.universeId);

  @override
  List<Object?> get props => [universeId];
}
