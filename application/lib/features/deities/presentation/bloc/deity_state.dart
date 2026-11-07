import 'package:equatable/equatable.dart';
import '../../domain/entities/deity_entity.dart';

abstract class DeityState extends Equatable {
  const DeityState();

  @override
  List<Object?> get props => [];
}

class DeityInitial extends DeityState {
  const DeityInitial();
}

class DeityLoading extends DeityState {
  const DeityLoading();
}

class DeityLoaded extends DeityState {
  final List<DeityEntity> allDeities;
  final List<DeityEntity> displayedDeities;
  final String selectedFamily;

  const DeityLoaded({
    required this.allDeities,
    required this.displayedDeities,
    this.selectedFamily = 'all',
  });

  Map<String, int> get familyCounts => {
        'all': allDeities.length,
        'shaiva': allDeities.where((d) => d.family == 'shaiva').length,
        'vaishnava': allDeities.where((d) => d.family == 'vaishnava').length,
        'shakta': allDeities.where((d) => d.family == 'shakta').length,
        'navgrah': allDeities.where((d) => d.family == 'navgrah').length,
      };

  @override
  List<Object?> get props => [allDeities, displayedDeities, selectedFamily];
}

class DeityError extends DeityState {
  final String message;

  const DeityError(this.message);

  @override
  List<Object?> get props => [message];
}

