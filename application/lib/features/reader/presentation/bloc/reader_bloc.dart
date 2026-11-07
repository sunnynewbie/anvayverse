import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/analytics/app_analytics_service.dart';
import '../../../library/domain/repositories/library_repository.dart';
import 'reader_event.dart';
import 'reader_state.dart';

export 'reader_event.dart';
export 'reader_state.dart';

class ReaderBloc extends Bloc<ReaderEvent, ReaderState> {
  final LibraryRepository? libraryRepository;
  final AppAnalyticsService? analyticsService;

  ReaderBloc({this.libraryRepository, this.analyticsService}) : super(const ReaderState()) {
    on<OpenWorkForReadingEvent>((event, emit) async {
      analyticsService?.trackWorkView(
        event.work.slug,
        category: event.work.form.forLocale('en'),
        title: event.work.title.forLocale('en'),
      );
      emit(state.copyWith(
        activeWork: event.work,
        isAutoScrolling: false,
        currentShlokaIndex: 0,
        isLoading: false,
        clearError: true,
      ));

      if (event.work.stanzas.isEmpty && libraryRepository != null) {
        emit(state.copyWith(isLoading: true));
        final res = await libraryRepository!.getWorkBySlug(event.work.slug);
        if (res.isSuccess && res.dataOrNull != null) {
          emit(state.copyWith(
            activeWork: res.dataOrNull,
            isLoading: false,
            clearError: true,
          ));
        } else {
          emit(state.copyWith(isLoading: false));
        }
      }
    });

    on<OpenWorkBySlugEvent>((event, emit) async {
      analyticsService?.trackWorkView(event.slug);
      emit(state.copyWith(
        isLoading: true,
        isAutoScrolling: false,
        currentShlokaIndex: 0,
        clearError: true,
      ));
      if (libraryRepository != null) {
        final res = await libraryRepository!.getWorkBySlug(event.slug);
        if (res.isSuccess && res.dataOrNull != null) {
          emit(state.copyWith(
            activeWork: res.dataOrNull,
            isLoading: false,
            clearError: true,
          ));
          return;
        }
      }
      emit(state.copyWith(
        isLoading: false,
        errorMessage: 'unableToLoadWork',
      ));
    });

    on<SetScriptModeEvent>((event, emit) {
      emit(state.copyWith(scriptMode: event.mode));
    });

    on<AdjustFontSizeEvent>((event, emit) {
      final newSize = (state.fontSize + event.delta).clamp(16.0, 30.0);
      emit(state.copyWith(fontSize: newSize));
    });

    on<ToggleAutoScrollEvent>((event, emit) {
      emit(state.copyWith(isAutoScrolling: !state.isAutoScrolling));
    });

    on<SetScrollSpeedEvent>((event, emit) {
      emit(state.copyWith(scrollSpeed: event.speed));
    });

    on<UpdateShlokaProgressEvent>((event, emit) {
      emit(state.copyWith(currentShlokaIndex: event.index));
    });

    on<ClearActiveWorkEvent>((event, emit) {
      emit(state.copyWith(
        clearActiveWork: true,
        isAutoScrolling: false,
        currentShlokaIndex: 0,
      ));
    });
  }
}
