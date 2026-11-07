import 'package:equatable/equatable.dart';

abstract class DeityEvent extends Equatable {
  const DeityEvent();

  @override
  List<Object?> get props => [];
}

class LoadDeitiesEvent extends DeityEvent {
  final String? languageCode;
  const LoadDeitiesEvent({this.languageCode});

  @override
  List<Object?> get props => [languageCode];
}

class FilterDeityFamilyEvent extends DeityEvent {
  final String family;

  const FilterDeityFamilyEvent(this.family);

  @override
  List<Object?> get props => [family];
}

