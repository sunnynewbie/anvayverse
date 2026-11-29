import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/submit_katha_report_usecase.dart';
import 'katha_report_event.dart';
import 'katha_report_state.dart';

class KathaReportBloc extends Bloc<KathaReportEvent, KathaReportState> {
  final SubmitKathaReportUseCase submitReportUseCase;

  KathaReportBloc({required this.submitReportUseCase})
      : super(const KathaReportInitial()) {
    on<SubmitReportEvent>(_onSubmitReport);
  }

  Future<void> _onSubmitReport(
    SubmitReportEvent event,
    Emitter<KathaReportState> emit,
  ) async {
    emit(const KathaReportSubmitting());
    final result = await submitReportUseCase(event.report);
    result.when(
      success: (reportId) => emit(KathaReportSuccess(reportId)),
      failure: (failure) => emit(KathaReportError(failure.message)),
    );
  }
}
