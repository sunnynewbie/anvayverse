import 'package:equatable/equatable.dart';

class SettingsState extends Equatable {
  final bool keepAwake;
  final bool autoScroll;
  final bool autoSync;
  final Map<String, dynamic>? versionData;
  final bool isLoadingVersion;

  const SettingsState({
    this.keepAwake = true,
    this.autoScroll = false,
    this.autoSync = true,
    this.versionData,
    this.isLoadingVersion = false,
  });

  SettingsState copyWith({
    bool? keepAwake,
    bool? autoScroll,
    bool? autoSync,
    Map<String, dynamic>? versionData,
    bool? isLoadingVersion,
  }) {
    return SettingsState(
      keepAwake: keepAwake ?? this.keepAwake,
      autoScroll: autoScroll ?? this.autoScroll,
      autoSync: autoSync ?? this.autoSync,
      versionData: versionData ?? this.versionData,
      isLoadingVersion: isLoadingVersion ?? this.isLoadingVersion,
    );
  }

  @override
  List<Object?> get props => [
        keepAwake,
        autoScroll,
        autoSync,
        versionData,
        isLoadingVersion,
      ];
}
