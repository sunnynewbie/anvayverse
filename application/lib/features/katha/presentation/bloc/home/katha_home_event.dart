import 'package:equatable/equatable.dart';

abstract class KathaHomeEvent extends Equatable {
  const KathaHomeEvent();

  @override
  List<Object?> get props => [];
}

class LoadKathaHomeEvent extends KathaHomeEvent {
  /// Refresh what is on screen without showing the spinner.
  final bool silent;

  const LoadKathaHomeEvent({this.silent = false});

  @override
  List<Object?> get props => [silent];
}

class SelectKathaWorldEvent extends KathaHomeEvent {
  final String universeId;

  const SelectKathaWorldEvent(this.universeId);

  @override
  List<Object?> get props => [universeId];
}

class LoadMoreKathaUniversesEvent extends KathaHomeEvent {
  const LoadMoreKathaUniversesEvent();
}
