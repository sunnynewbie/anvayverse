import 'package:equatable/equatable.dart';

abstract class KathaReportState extends Equatable {
  const KathaReportState();

  @override
  List<Object?> get props => [];
}

class KathaReportInitial extends KathaReportState {
  const KathaReportInitial();
}

class KathaReportSubmitting extends KathaReportState {
  const KathaReportSubmitting();
}

class KathaReportSuccess extends KathaReportState {
  final String reportId;

  const KathaReportSuccess(this.reportId);

  @override
  List<Object?> get props => [reportId];
}

class KathaReportError extends KathaReportState {
  final String message;

  const KathaReportError(this.message);

  @override
  List<Object?> get props => [message];
}
