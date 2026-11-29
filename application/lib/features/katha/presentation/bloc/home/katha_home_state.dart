import 'package:equatable/equatable.dart';
import '../../../domain/usecases/get_katha_home_usecase.dart';

abstract class KathaHomeState extends Equatable {
  const KathaHomeState();

  @override
  List<Object?> get props => [];
}

class KathaHomeInitial extends KathaHomeState {
  const KathaHomeInitial();
}

class KathaHomeLoading extends KathaHomeState {
  const KathaHomeLoading();
}

class KathaHomeLoaded extends KathaHomeState {
  final KathaHomeData data;
  final bool isLoadingMore;

  const KathaHomeLoaded(this.data, {this.isLoadingMore = false});

  @override
  List<Object?> get props => [data, isLoadingMore];

  KathaHomeLoaded copyWith({
    KathaHomeData? data,
    bool? isLoadingMore,
  }) {
    return KathaHomeLoaded(
      data ?? this.data,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

class KathaHomeError extends KathaHomeState {
  final String message;

  const KathaHomeError(this.message);

  @override
  List<Object?> get props => [message];
}
