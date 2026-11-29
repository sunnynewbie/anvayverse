import 'package:equatable/equatable.dart';
import '../../../domain/entities/report.dart';

abstract class KathaReportEvent extends Equatable {
  const KathaReportEvent();

  @override
  List<Object?> get props => [];
}

class SubmitReportEvent extends KathaReportEvent {
  final KathaReport report;

  const SubmitReportEvent(this.report);

  @override
  List<Object?> get props => [report];
}
