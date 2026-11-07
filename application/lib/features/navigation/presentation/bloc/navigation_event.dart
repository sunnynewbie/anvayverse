import 'package:equatable/equatable.dart';

enum AppTab { home, deities, library, niyam, search, settings }

abstract class NavigationEvent extends Equatable {
  const NavigationEvent();

  @override
  List<Object?> get props => [];
}

class ChangeTabEvent extends NavigationEvent {
  final AppTab tab;
  const ChangeTabEvent(this.tab);

  @override
  List<Object?> get props => [tab];
}

class PopTabEvent extends NavigationEvent {
  const PopTabEvent();
}

