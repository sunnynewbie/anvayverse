import '../../domain/entities/label_entity.dart';

class LabelModel extends LabelEntity {
  const LabelModel({
    required super.gu,
    required super.gujlish,
    super.hi,
    super.sa,
    super.mr,
    super.bn,
    super.ta,
    super.te,
    super.en,
  });

  factory LabelModel.fromJson(Map<String, dynamic> json) {
    return LabelModel(
      gu: json['gu'] as String? ?? '',
      gujlish: json['gujlish'] as String? ?? '',
      hi: json['hi'] as String?,
      sa: json['sa'] as String?,
      mr: json['mr'] as String?,
      bn: json['bn'] as String?,
      ta: json['ta'] as String?,
      te: json['te'] as String?,
      en: json['en'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'gu': gu,
        'gujlish': gujlish,
        if (hi != null) 'hi': hi,
        if (sa != null) 'sa': sa,
        if (mr != null) 'mr': mr,
        if (bn != null) 'bn': bn,
        if (ta != null) 'ta': ta,
        if (te != null) 'te': te,
        if (en != null) 'en': en,
      };
}

