import 'package:equatable/equatable.dart';
import '../../domain/entities/work_entity.dart';

abstract class LibraryState extends Equatable {
  const LibraryState();

  @override
  List<Object?> get props => [];
}

class LibraryInitial extends LibraryState {
  const LibraryInitial();
}

class LibraryLoading extends LibraryState {
  const LibraryLoading();
}

class LibraryLoaded extends LibraryState {
  final List<WorkEntity> allWorks;
  final List<WorkEntity> displayedWorks;
  final String selectedCategory;
  final String? selectedDeityId;
  final String searchQuery;

  const LibraryLoaded({
    required this.allWorks,
    required this.displayedWorks,
    this.selectedCategory = 'all',
    this.selectedDeityId,
    this.searchQuery = '',
  });

  Map<String, int> get categoryCounts {
    final counts = <String, int>{
      'all': allWorks.length,
    };
    for (final w in allWorks) {
      counts[w.formId] = (counts[w.formId] ?? 0) + 1;
    }
    return counts;
  }

  @override
  List<Object?> get props => [
        allWorks,
        displayedWorks,
        selectedCategory,
        selectedDeityId,
        searchQuery,
      ];
}

class LibraryError extends LibraryState {
  final String message;

  const LibraryError(this.message);

  @override
  List<Object?> get props => [message];
}

