import '../../../../core/utils/result.dart';
import '../entities/report.dart';
import '../repositories/katha_repository.dart';

class SubmitKathaReportUseCase {
  final KathaRepository repository;

  SubmitKathaReportUseCase(this.repository);

  Future<Result<String>> call(KathaReport report) {
    return repository.submitReport(report);
  }
}
