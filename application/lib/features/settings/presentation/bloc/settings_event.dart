import 'package:equatable/equatable.dart';

abstract class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => [];
}

class LoadContentVersionEvent extends SettingsEvent {
  const LoadContentVersionEvent();
}

class ToggleSettingsKeepAwakeEvent extends SettingsEvent {
  final bool value;
  const ToggleSettingsKeepAwakeEvent(this.value);

  @override
  List<Object?> get props => [value];
}

class ToggleSettingsAutoScrollEvent extends SettingsEvent {
  final bool value;
  const ToggleSettingsAutoScrollEvent(this.value);

  @override
  List<Object?> get props => [value];
}

class ToggleSettingsAutoSyncEvent extends SettingsEvent {
  final bool value;
  const ToggleSettingsAutoSyncEvent(this.value);

  @override
  List<Object?> get props => [value];
}
