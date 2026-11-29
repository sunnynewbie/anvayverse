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
  final bool isLoadingMore;

  const KathaUniverseLoaded(this.details, {this.isLoadingMore = false});

  @override
  List<Object?> get props => [details, isLoadingMore];

  KathaUniverseLoaded copyWith({
    KathaUniverseDetails? details,
    bool? isLoadingMore,
  }) {
    return KathaUniverseLoaded(
      details ?? this.details,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

class KathaUniverseError extends KathaUniverseState {
  final String message;

  const KathaUniverseError(this.message);

  @override
  List<Object?> get props => [message];
}
