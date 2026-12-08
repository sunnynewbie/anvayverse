import 'package:equatable/equatable.dart';

enum KathaReportCategory {
  factualInaccuracy,
  translationIssue,
  inappropriateContent,
  illustrationIssue,
  brokenSourceLink,
  incorrectEditionOrTranslator,
  missingAttribution,
  other,
}

extension KathaReportCategoryExtension on KathaReportCategory {
  String getDisplayName(String lang) {
    switch (this) {
      case KathaReportCategory.factualInaccuracy:
        return lang == 'gu' ? 'તથ્ય ભૂલ (Factual Inaccuracy)' : 'Factual Inaccuracy';
      case KathaReportCategory.translationIssue:
        return lang == 'gu' ? 'ભાષાંતર સમસ્યા (Translation Issue)' : 'Translation Issue';
      case KathaReportCategory.inappropriateContent:
        return lang == 'gu' ? 'અયોગ્ય સામગ્રી (Inappropriate Content)' : 'Inappropriate Content';
      case KathaReportCategory.illustrationIssue:
        return lang == 'gu' ? 'ચિત્ર સંબંધિત ખામી (Illustration Issue)' : 'Illustration Issue';
      case KathaReportCategory.brokenSourceLink:
        return lang == 'gu' ? 'સંદર્ભ લિંક ખામી (Broken Source Link)' : 'Broken Source Link';
      case KathaReportCategory.incorrectEditionOrTranslator:
        return lang == 'gu' ? 'ખોટી આવૃત્તિ/અનુવાદક (Incorrect Edition/Translator)' : 'Incorrect Edition/Translator';
      case KathaReportCategory.missingAttribution:
        return lang == 'gu' ? 'સંદર્ભ ખૂટે છે (Missing Attribution)' : 'Missing Attribution';
      case KathaReportCategory.other:
        return lang == 'gu' ? 'અન્ય (Other)' : 'Other';
    }
  }
}

class KathaReport extends Equatable {
  final String id;
  final String? universeId;
  final String? storyId;
  final String? segmentId;
  final KathaReportCategory category;
  final String description;
  final String languageCode;
  final DateTime createdAt;

  const KathaReport({
    required this.id,
    this.universeId,
    this.storyId,
    this.segmentId,
    required this.category,
    required this.description,
    required this.languageCode,
    required this.createdAt,
  });

  /// The stored form, which is also what is uploaded.
  Map<String, dynamic> toJson() => {
        'id': id,
        if (universeId?.isNotEmpty ?? false) 'universeId': universeId,
        if (storyId?.isNotEmpty ?? false) 'storyId': storyId,
        if (segmentId?.isNotEmpty ?? false) 'segmentId': segmentId,
        'category': category.name,
        // The server refuses longer text.
        'description': description.length > 2000
            ? description.substring(0, 2000)
            : description,
        'languageCode': languageCode,
        'createdAt': createdAt.toUtc().toIso8601String(),
      };

  factory KathaReport.fromJson(Map<String, dynamic> json) => KathaReport(
        id: json['id'] as String,
        universeId: json['universeId'] as String?,
        storyId: json['storyId'] as String?,
        segmentId: json['segmentId'] as String?,
        category: KathaReportCategory.values
                .where((c) => c.name == json['category'])
                .firstOrNull ??
            KathaReportCategory.other,
        description: json['description'] as String? ?? '',
        languageCode: json['languageCode'] as String? ?? 'gu',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );

  @override
  List<Object?> get props => [
        id,
        universeId,
        storyId,
        segmentId,
        category,
        description,
        languageCode,
        createdAt,
      ];
}
