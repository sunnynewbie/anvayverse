import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/get_katha_universe_usecase.dart';
import 'katha_universe_event.dart';
import 'katha_universe_state.dart';

class KathaUniverseBloc extends Bloc<KathaUniverseEvent, KathaUniverseState> {
  final GetKathaUniverseUseCase getKathaUniverseUseCase;

  KathaUniverseBloc({required this.getKathaUniverseUseCase})
      : super(const KathaUniverseInitial()) {
    on<LoadKathaUniverseEvent>(_onLoadUniverse);
  }

  Future<void> _onLoadUniverse(
    LoadKathaUniverseEvent event,
    Emitter<KathaUniverseState> emit,
  ) async {
    emit(const KathaUniverseLoading());
    final result = await getKathaUniverseUseCase(event.universeId);
    result.when(
      success: (details) => emit(KathaUniverseLoaded(details)),
      failure: (failure) => emit(KathaUniverseError(failure.message)),
    );
  }
}
