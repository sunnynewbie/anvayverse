import 'package:equatable/equatable.dart';
import '../../../library/domain/entities/work_entity.dart';
import 'reader_event.dart';

class ReaderState extends Equatable {
  final WorkEntity? activeWork;
  final ScriptMode scriptMode;
  final double fontSize;
  final bool isAutoScrolling;
  final double scrollSpeed;
  final int currentShlokaIndex;
  final bool isLoading;
  final String? errorMessage;

  const ReaderState({
    this.activeWork,
    this.scriptMode = ScriptMode.gu,
    this.fontSize = 22.0,
    this.isAutoScrolling = false,
    this.scrollSpeed = 1.0,
    this.currentShlokaIndex = 0,
    this.isLoading = false,
    this.errorMessage,
  });

  ReaderState copyWith({
    WorkEntity? activeWork,
    bool clearActiveWork = false,
    ScriptMode? scriptMode,
    double? fontSize,
    bool? isAutoScrolling,
    double? scrollSpeed,
    int? currentShlokaIndex,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ReaderState(
      activeWork: clearActiveWork ? null : (activeWork ?? this.activeWork),
      scriptMode: scriptMode ?? this.scriptMode,
      fontSize: fontSize ?? this.fontSize,
      isAutoScrolling: isAutoScrolling ?? this.isAutoScrolling,
      scrollSpeed: scrollSpeed ?? this.scrollSpeed,
      currentShlokaIndex: currentShlokaIndex ?? this.currentShlokaIndex,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        activeWork,
        scriptMode,
        fontSize,
        isAutoScrolling,
        scrollSpeed,
        currentShlokaIndex,
        isLoading,
        errorMessage,
      ];
}

