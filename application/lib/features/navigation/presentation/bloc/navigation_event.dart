import 'package:equatable/equatable.dart';

enum AppTab { home, worlds, search, bookmarks, settings, deities, library, niyam }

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

