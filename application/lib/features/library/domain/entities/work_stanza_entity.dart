import 'package:equatable/equatable.dart';
import 'label_entity.dart';

class WorkStanzaEntity extends Equatable {
  final int order;
  final LabelEntity label;
  final String text;
  final String? textDeva;
  final String? iast;
  final String? meaning;
  final bool isRefrain;

  const WorkStanzaEntity({
    required this.order,
    required this.label,
    required this.text,
    this.textDeva,
    this.iast,
    this.meaning,
    this.isRefrain = false,
  });

  @override
  List<Object?> get props => [order, label, text, textDeva, iast, meaning, isRefrain];
}

