import 'package:equatable/equatable.dart';
import '../../../deities/domain/entities/deity_entity.dart';
import '../../../library/domain/entities/work_entity.dart';

abstract class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object?> get props => [];
}

class HomeInitial extends HomeState {
  const HomeInitial();
}

class HomeLoading extends HomeState {
  const HomeLoading();
}

class HomeLoaded extends HomeState {
  final WorkEntity featuredWork;
  final List<DeityEntity> deities;
  final List<WorkEntity> popularWorks;
  final String currentAuspiciousDate;
  final String timeGreeting;
  final String featuredDayBadge;
  final int totalDeitiesCount;
  final int totalWorksCount;
  final Map<String, int> categoryCounts;

  const HomeLoaded({
    required this.featuredWork,
    required this.deities,
    required this.popularWorks,
    required this.currentAuspiciousDate,
    required this.timeGreeting,
    required this.featuredDayBadge,
    required this.totalDeitiesCount,
    required this.totalWorksCount,
    required this.categoryCounts,
  });

  @override
  List<Object?> get props => [
        featuredWork,
        deities,
        popularWorks,
        currentAuspiciousDate,
        timeGreeting,
        featuredDayBadge,
        totalDeitiesCount,
        totalWorksCount,
        categoryCounts,
      ];
}

class HomeError extends HomeState {
  final String message;

  const HomeError(this.message);

  @override
  List<Object?> get props => [message];
}

