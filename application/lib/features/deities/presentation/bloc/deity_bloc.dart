import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_deities_usecase.dart';
import 'deity_event.dart';
import 'deity_state.dart';

export 'deity_event.dart';
export 'deity_state.dart';

class DeityBloc extends Bloc<DeityEvent, DeityState> {
  final GetDeitiesUseCase getDeitiesUseCase;

  DeityBloc({required this.getDeitiesUseCase}) : super(const DeityInitial()) {
    on<LoadDeitiesEvent>((event, emit) async {
      final currentFamily =
          state is DeityLoaded ? (state as DeityLoaded).selectedFamily : 'all';
      emit(const DeityLoading());
      final res = await getDeitiesUseCase();
      res.when(
        success: (data) {
          final filtered = currentFamily == 'all'
              ? data
              : data.where((d) => d.family == currentFamily).toList();
          emit(DeityLoaded(
            allDeities: data,
            displayedDeities: filtered,
            selectedFamily: currentFamily,
          ));
        },
        failure: (f) => emit(DeityError(f.localizedMessage(event.languageCode))),
      );
    });

    on<FilterDeityFamilyEvent>((event, emit) {
      if (state is DeityLoaded) {
        final current = state as DeityLoaded;
        final filtered = event.family == 'all'
            ? current.allDeities
            : current.allDeities.where((d) => d.family == event.family).toList();
        emit(DeityLoaded(
          allDeities: current.allDeities,
          displayedDeities: filtered,
          selectedFamily: event.family,
        ));
      }
    });
  }
}
