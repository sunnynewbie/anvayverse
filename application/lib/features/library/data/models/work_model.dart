import '../../domain/entities/work_entity.dart';
import 'label_model.dart';
import 'work_stanza_model.dart';

class WorkModel extends WorkEntity {
  const WorkModel({
    required super.slug,
    required super.title,
    required super.deityId,
    required super.deity,
    required super.formId,
    required super.form,
    required super.occasionIds,
    super.authorName,
    super.language,
    super.script,
    super.durationMin,
    required super.status,
    super.version,
    required super.stanzas,
  });

  factory WorkModel.fromJson(Map<String, dynamic> json) {
    return WorkModel(
      slug: json['slug'] as String? ?? json['_id'] as String? ?? '',
      title: LabelModel.fromJson(
        (json['title'] as Map<String, dynamic>?) ?? {'gu': '', 'gujlish': ''},
      ),
      deityId: json['deityId'] as String? ?? '',
      deity: LabelModel.fromJson(
        (json['deity'] as Map<String, dynamic>?) ?? {'gu': '', 'gujlish': ''},
      ),
      formId: json['formId'] as String? ?? '',
      form: LabelModel.fromJson(
        (json['form'] as Map<String, dynamic>?) ?? {'gu': '', 'gujlish': ''},
      ),
      occasionIds: (json['occasionIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      authorName: json['authorName'] as String?,
      language: json['language'] as String? ?? 'gu',
      script: json['script'] as String? ?? 'gu',
      durationMin: json['durationMin'] is int
          ? json['durationMin'] as int
          : int.tryParse(json['durationMin']?.toString() ?? ''),
      status: json['status'] as String? ?? 'published',
      version: json['version'] as int? ?? 1,
      stanzas: (json['stanzas'] as List<dynamic>?)
              ?.map((e) => WorkStanzaModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() => {
        'slug': slug,
        'title': (title as LabelModel).toJson(),
        'deityId': deityId,
        'deity': (deity as LabelModel).toJson(),
        'formId': formId,
        'form': (form as LabelModel).toJson(),
        'occasionIds': occasionIds,
        if (authorName != null) 'authorName': authorName,
        'language': language,
        'script': script,
        if (durationMin != null) 'durationMin': durationMin,
        'status': status,
        'version': version,
        'stanzas': stanzas.map((e) => (e as WorkStanzaModel).toJson()).toList(),
      };
}

