import 'package:equatable/equatable.dart';
import '../../../domain/usecases/get_katha_universe_usecase.dart';

abstract class KathaUniverseState extends Equatable {
  const KathaUniverseState();

  @override
  List<Object?> get props => [];
}

class KathaUniverseInitial extends KathaUniverseState {
  const KathaUniverseInitial();
}

class KathaUniverseLoading extends KathaUniverseState {
  const KathaUniverseLoading();
}

class KathaUniverseLoaded extends KathaUniverseState {
  final KathaUniverseDetails details;

  const KathaUniverseLoaded(this.details);

  @override
  List<Object?> get props => [details];
}

class KathaUniverseError extends KathaUniverseState {
  final String message;

  const KathaUniverseError(this.message);

  @override
  List<Object?> get props => [message];
}
