import 'package:equatable/equatable.dart';

abstract class KathaHomeEvent extends Equatable {
  const KathaHomeEvent();

  @override
  List<Object?> get props => [];
}

class LoadKathaHomeEvent extends KathaHomeEvent {
  const LoadKathaHomeEvent();
}

class LoadMoreKathaUniversesEvent extends KathaHomeEvent {
  const LoadMoreKathaUniversesEvent();
}
