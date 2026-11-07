import 'package:equatable/equatable.dart';
import '../../../library/domain/entities/work_entity.dart';

enum ScriptMode { gu, dual, iast }

abstract class ReaderEvent extends Equatable {
  const ReaderEvent();

  @override
  List<Object?> get props => [];
}

class OpenWorkForReadingEvent extends ReaderEvent {
  final WorkEntity work;

  const OpenWorkForReadingEvent(this.work);

  @override
  List<Object?> get props => [work];
}

class OpenWorkBySlugEvent extends ReaderEvent {
  final String slug;

  const OpenWorkBySlugEvent(this.slug);

  @override
  List<Object?> get props => [slug];
}

class SetScriptModeEvent extends ReaderEvent {
  final ScriptMode mode;

  const SetScriptModeEvent(this.mode);

  @override
  List<Object?> get props => [mode];
}

class AdjustFontSizeEvent extends ReaderEvent {
  final double delta;

  const AdjustFontSizeEvent(this.delta);

  @override
  List<Object?> get props => [delta];
}

class ToggleAutoScrollEvent extends ReaderEvent {
  const ToggleAutoScrollEvent();
}

class SetScrollSpeedEvent extends ReaderEvent {
  final double speed;

  const SetScrollSpeedEvent(this.speed);

  @override
  List<Object?> get props => [speed];
}

class UpdateShlokaProgressEvent extends ReaderEvent {
  final int index;

  const UpdateShlokaProgressEvent(this.index);

  @override
  List<Object?> get props => [index];
}

class ClearActiveWorkEvent extends ReaderEvent {
  const ClearActiveWorkEvent();
}

