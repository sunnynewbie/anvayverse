import '../../domain/entities/work_stanza_entity.dart';
import 'label_model.dart';

class WorkStanzaModel extends WorkStanzaEntity {
  const WorkStanzaModel({
    required super.order,
    required super.label,
    required super.text,
    super.textDeva,
    super.iast,
    super.meaning,
    super.isRefrain,
  });

  factory WorkStanzaModel.fromJson(Map<String, dynamic> json) {
    return WorkStanzaModel(
      order: json['order'] as int? ?? 1,
      label: LabelModel.fromJson(
        (json['label'] as Map<String, dynamic>?) ?? {'gu': '', 'gujlish': ''},
      ),
      text: json['text'] as String? ?? '',
      textDeva: json['textDeva'] as String?,
      iast: json['iast'] as String?,
      meaning: json['meaning'] as String?,
      isRefrain: json['isRefrain'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'order': order,
        'label': (label as LabelModel).toJson(),
        'text': text,
        if (textDeva != null) 'textDeva': textDeva,
        if (iast != null) 'iast': iast,
        if (meaning != null) 'meaning': meaning,
        'isRefrain': isRefrain,
      };
}

