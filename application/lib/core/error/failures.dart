import 'package:equatable/equatable.dart';
import '../localization/app_localizations.dart';

abstract class Failure extends Equatable {
  final String message;
  const Failure(this.message);

  String localizedMessage([String? languageCode]) => message;

  @override
  List<Object?> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Server connection error']);

  @override
  String localizedMessage([String? languageCode]) {
    return AppLocalizations.getLocalizedString('serverError', languageCode);
  }
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Offline cache unavailable']);

  @override
  String localizedMessage([String? languageCode]) {
    return AppLocalizations.getLocalizedString('cacheError', languageCode);
  }
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Requested item not found']);

  @override
  String localizedMessage([String? languageCode]) {
    return AppLocalizations.getLocalizedString('notFoundError', languageCode);
  }
}

class WorkNotFoundFailure extends NotFoundFailure {
  const WorkNotFoundFailure([super.message = 'Work not found']);

  @override
  String localizedMessage([String? languageCode]) {
    return AppLocalizations.getLocalizedString('workNotFound', languageCode);
  }
}

class DeityNotFoundFailure extends NotFoundFailure {
  const DeityNotFoundFailure([super.message = 'Deity not found']);

  @override
  String localizedMessage([String? languageCode]) {
    return AppLocalizations.getLocalizedString('deityNotFound', languageCode);
  }
}

