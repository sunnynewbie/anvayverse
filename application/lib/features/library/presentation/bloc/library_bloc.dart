import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/work_entity.dart';
import '../../domain/usecases/get_works_usecase.dart';
import '../../domain/usecases/search_works_usecase.dart';
import 'library_event.dart';
import 'library_state.dart';

export 'library_event.dart';
export 'library_state.dart';

class LibraryBloc extends Bloc<LibraryEvent, LibraryState> {
  final GetWorksUseCase getWorksUseCase;
  final SearchWorksUseCase searchWorksUseCase;

  LibraryBloc({
    required this.getWorksUseCase,
    required this.searchWorksUseCase,
  }) : super(const LibraryInitial()) {
    on<LoadWorksEvent>((event, emit) async {
      emit(const LibraryLoading());
      final res = await getWorksUseCase(language: event.languageCode);
      res.when(
        success: (data) {
          final cat = event.initialCategory ?? 'all';
          final deity = event.initialDeityId;
          var filtered = data;
          if (cat != 'all') {
            filtered = filtered
                .where((w) =>
                    w.formId == cat ||
                    (cat == 'stotra' && (w.formId == 'stuti' || w.formId == 'stotra')))
                .toList();
          }
          if (deity != null && deity.isNotEmpty) {
            filtered = filtered.where((w) => w.deityId == deity).toList();
          }
          emit(LibraryLoaded(
            allWorks: data,
            displayedWorks: filtered,
            selectedCategory: cat,
            selectedDeityId: deity,
          ));
        },
        failure: (f) => emit(LibraryError(f.localizedMessage(event.languageCode))),
      );
    });

    on<FilterCategoryEvent>((event, emit) async {
      List<WorkEntity> all;
      if (state is LibraryLoaded) {
        all = (state as LibraryLoaded).allWorks;
      } else {
        emit(const LibraryLoading());
        final res = await getWorksUseCase();
        final fetched = res.when(
          success: (data) => data,
          failure: (f) => null,
        );
        if (fetched == null) {
          emit(const LibraryError('loadError'));
          return;
        }
        all = fetched;
      }

      final filtered = event.categoryId == 'all'
          ? all
          : all
              .where((w) =>
                  w.formId == event.categoryId ||
                  (event.categoryId == 'stotra' &&
                      (w.formId == 'stuti' || w.formId == 'stotra')))
              .toList();

      emit(LibraryLoaded(
        allWorks: all,
        displayedWorks: filtered,
        selectedCategory: event.categoryId,
        selectedDeityId: null,
      ));
    });

    on<FilterByDeityEvent>((event, emit) async {
      List<WorkEntity> all;
      if (state is LibraryLoaded) {
        all = (state as LibraryLoaded).allWorks;
      } else {
        emit(const LibraryLoading());
        final res = await getWorksUseCase();
        final fetched = res.when(
          success: (data) => data,
          failure: (f) => null,
        );
        if (fetched == null) {
          emit(const LibraryError('loadError'));
          return;
        }
        all = fetched;
      }

      final filtered = all.where((w) => w.deityId == event.deityId).toList();

      emit(LibraryLoaded(
        allWorks: all,
        displayedWorks: filtered,
        selectedCategory: 'all',
        selectedDeityId: event.deityId,
      ));
    });

    on<SearchQueryEvent>((event, emit) async {
      if (state is LibraryLoaded) {
        final current = state as LibraryLoaded;
        final res = await searchWorksUseCase(event.query);
        res.when(
          success: (data) => emit(LibraryLoaded(
            allWorks: current.allWorks,
            displayedWorks: data,
            selectedCategory: current.selectedCategory,
            searchQuery: event.query,
          )),
          failure: (f) => emit(LibraryError(f.localizedMessage())),
        );
      }
    });
  }
}
