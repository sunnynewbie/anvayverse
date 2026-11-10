import 'package:equatable/equatable.dart';

class KathaSource extends Equatable {
  final String id;
  final String workTitle;
  final String traditionOrVersion;
  final String? edition;
  final String? translator;
  final String? publisherOrRepository;
  final int? publicationYear;
  final String? licenceName;
  final String? licenceUrl;
  final bool publicDomainStatus;
  final String? sourceUrl;
  final String? notes;
  final String? passageReference;
  final String? relevanceNote;

  const KathaSource({
    required this.id,
    required this.workTitle,
    required this.traditionOrVersion,
    this.edition,
    this.translator,
    this.publisherOrRepository,
    this.publicationYear,
    this.licenceName,
    this.licenceUrl,
    this.publicDomainStatus = true,
    this.sourceUrl,
    this.notes,
    this.passageReference,
    this.relevanceNote,
  });

  factory KathaSource.fromJson(Map<String, dynamic> json) {
    // Check if nested under 'source'
    final srcObj = (json['source'] is Map<String, dynamic>) ? json['source'] as Map<String, dynamic> : json;

    return KathaSource(
      id: (json['id'] ?? srcObj['id'] ?? 'src-${srcObj['work_title'] ?? 'unknown'}') as String,
      workTitle: (srcObj['workTitle'] ?? srcObj['work_title'] ?? '') as String,
      traditionOrVersion: (srcObj['traditionOrVersion'] ?? srcObj['tradition_or_version'] ?? '') as String,
      edition: (srcObj['edition']) as String?,
      translator: (srcObj['translator']) as String?,
      publisherOrRepository: (srcObj['publisherOrRepository'] ?? srcObj['publisher_or_repository']) as String?,
      publicationYear: (srcObj['publicationYear'] ?? srcObj['publication_year'] as num?)?.toInt(),
      licenceName: (srcObj['licenceName'] ?? srcObj['licence_name']) as String?,
      licenceUrl: (srcObj['licenceUrl'] ?? srcObj['licence_url']) as String?,
      publicDomainStatus: (srcObj['publicDomainStatus'] ?? (srcObj['public_domain_status'] == 'PUBLIC_DOMAIN_VERIFIED')) == true,
      sourceUrl: (srcObj['sourceUrl'] ?? srcObj['source_url']) as String?,
      notes: (srcObj['notes']) as String?,
      passageReference: (json['passageReference'] ?? json['passage_reference'] ?? srcObj['passageReference']) as String?,
      relevanceNote: (json['relevanceNote'] ?? json['relevance_note'] ?? srcObj['relevanceNote']) as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'workTitle': workTitle,
      'traditionOrVersion': traditionOrVersion,
      if (edition != null) 'edition': edition,
      if (translator != null) 'translator': translator,
      if (publisherOrRepository != null) 'publisherOrRepository': publisherOrRepository,
      if (publicationYear != null) 'publicationYear': publicationYear,
      if (licenceName != null) 'licenceName': licenceName,
      if (licenceUrl != null) 'licenceUrl': licenceUrl,
      'publicDomainStatus': publicDomainStatus,
      if (sourceUrl != null) 'sourceUrl': sourceUrl,
      if (notes != null) 'notes': notes,
      if (passageReference != null) 'passageReference': passageReference,
      if (relevanceNote != null) 'relevanceNote': relevanceNote,
    };
  }

  @override
  List<Object?> get props => [
        id,
        workTitle,
        traditionOrVersion,
        edition,
        translator,
        publisherOrRepository,
        publicationYear,
        licenceName,
        licenceUrl,
        publicDomainStatus,
        sourceUrl,
        notes,
        passageReference,
        relevanceNote,
      ];
}
