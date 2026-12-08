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
