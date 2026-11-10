import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/get_katha_home_usecase.dart';
import 'katha_home_event.dart';
import 'katha_home_state.dart';

class KathaHomeBloc extends Bloc<KathaHomeEvent, KathaHomeState> {
  final GetKathaHomeUseCase getKathaHomeUseCase;

  KathaHomeBloc({required this.getKathaHomeUseCase}) : super(const KathaHomeInitial()) {
    on<LoadKathaHomeEvent>(_onLoadHome);
  }

  Future<void> _onLoadHome(
    LoadKathaHomeEvent event,
    Emitter<KathaHomeState> emit,
  ) async {
    emit(const KathaHomeLoading());
    final result = await getKathaHomeUseCase();
    result.when(
      success: (data) => emit(KathaHomeLoaded(data)),
      failure: (failure) => emit(KathaHomeError(failure.message)),
    );
  }
}
