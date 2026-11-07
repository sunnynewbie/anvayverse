import 'package:equatable/equatable.dart';
import 'label_entity.dart';
import 'work_stanza_entity.dart';

class WorkEntity extends Equatable {
  final String slug;
  final LabelEntity title;
  final String deityId;
  final LabelEntity deity;
  final String formId;
  final LabelEntity form;
  final List<String> occasionIds;
  final String? authorName;
  final String language;
  final String script;
  final int? durationMin;
  final String status;
  final int version;
  final List<WorkStanzaEntity> stanzas;

  const WorkEntity({
    required this.slug,
    required this.title,
    required this.deityId,
    required this.deity,
    required this.formId,
    required this.form,
    required this.occasionIds,
    this.authorName,
    this.language = 'gu',
    this.script = 'gu',
    this.durationMin,
    required this.status,
    this.version = 1,
    required this.stanzas,
  });

  bool get isNewDeity => deityId == 'D18' || deityId == 'D19' || deityId == 'D20';

  @override
  List<Object?> get props => [
        slug,
        title,
        deityId,
        deity,
        formId,
        form,
        occasionIds,
        authorName,
        language,
        script,
        durationMin,
        status,
        version,
        stanzas,
      ];
}

