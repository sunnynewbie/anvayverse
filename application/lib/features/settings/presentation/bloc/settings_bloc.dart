import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_service.dart';
import 'settings_event.dart';
import 'settings_state.dart';

export 'settings_event.dart';
export 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final ApiService? apiService;

  SettingsBloc({this.apiService}) : super(const SettingsState()) {
    on<LoadContentVersionEvent>(_onLoadContentVersion);
    on<ToggleSettingsKeepAwakeEvent>((event, emit) {
      emit(state.copyWith(keepAwake: event.value));
    });
    on<ToggleSettingsAutoScrollEvent>((event, emit) {
      emit(state.copyWith(autoScroll: event.value));
    });
    on<ToggleSettingsAutoSyncEvent>((event, emit) {
      emit(state.copyWith(autoSync: event.value));
    });
  }

  Future<void> _onLoadContentVersion(
    LoadContentVersionEvent event,
    Emitter<SettingsState> emit,
  ) async {
    if (apiService == null) {
      emit(state.copyWith(isLoadingVersion: false));
      return;
    }
    emit(state.copyWith(isLoadingVersion: true));
    try {
      final data = await apiService!.getLatestContentVersion();
      emit(state.copyWith(
        versionData: data,
        isLoadingVersion: false,
      ));
    } catch (_) {
      emit(state.copyWith(isLoadingVersion: false));
    }
  }
}
