import 'package:equatable/equatable.dart';

abstract class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

class LoadHomeFeedEvent extends HomeEvent {
  final String? languageCode;
  const LoadHomeFeedEvent({this.languageCode});

  @override
  List<Object?> get props => [languageCode];
}

