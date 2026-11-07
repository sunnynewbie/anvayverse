import '../../domain/entities/deity_entity.dart';

class DeityModel extends DeityEntity {
  const DeityModel({
    required super.id,
    super.parentId,
    required super.gu,
    required super.gujlish,
    super.hi,
    super.sa,
    super.mr,
    super.bn,
    super.ta,
    super.te,
    super.en,
    super.count,
    required super.icon,
    required super.family,
    super.isNew,
    super.imageUrl,
    super.avatarUrl,
    super.mediaAssetId,
  });

  factory DeityModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String? ?? '';
    final parentId = json['parentId'] as String?;

    // Extract Gujarati and Gujlish titles from root or nested name object
    final nameObj = json['name'] as Map<String, dynamic>?;
    final gu = json['gu'] as String? ?? nameObj?['gu'] as String? ?? '';
    final gujlish = json['gujlish'] as String? ?? nameObj?['gujlish'] as String? ?? '';
    final hi = json['hi'] as String? ?? nameObj?['hi'] as String?;
    final sa = json['sa'] as String? ?? nameObj?['sa'] as String?;
    final mr = json['mr'] as String? ?? nameObj?['mr'] as String?;
    final bn = json['bn'] as String? ?? nameObj?['bn'] as String?;
    final ta = json['ta'] as String? ?? nameObj?['ta'] as String?;
    final te = json['te'] as String? ?? nameObj?['te'] as String?;
    final en = json['en'] as String? ?? nameObj?['en'] as String?;

    // Extract image metadata from API
    final imageUrl = json['imageUrl'] as String?;
    final avatarUrl = json['avatarUrl'] as String?;
    final mediaAssetId = json['mediaAssetId'] as String?;

    // Assign canonical icon based on deity ID
    final icon = switch (id) {
      'D01' => '🐘',
      'D02' || 'D02-somnath' || 'D02-nageshwar' => '🔱',
      'D18' => '⚔️',
      'D07' || 'D07-ambaji' || 'D07-bahucharaji' || 'D07-khodiyar' || 'D07-chamunda' || 'D07-mahakali' || 'D07-durga' => '🦁',
      'D19' => '🌊',
      'D20' => '🍲',
      'D03' => '🪷',
      'D04' => '🏹',
      'D05' || 'D05-dwarkadhish' || 'D05-shrinathji' || 'D05-balkrishna' => '🦚',
      'D06' => '🚩',
      'D08' => '✨',
      'D09' => '🪕',
      'D10' => '📿',
      'D11' => '☀️',
      'D12' => '🪐',
      'D13' => '🌿',
      'D14' => '🕊️',
      'D15' => '⚜️',
      'D17' => '🌌',
      _ => '🕉️',
    };

    // Assign family categorization
    final family = (json['family'] as String?) ??
        switch (id) {
          'D02' || 'D18' || 'D02-somnath' || 'D02-nageshwar' => 'shaiva',
          'D03' || 'D04' || 'D05' || 'D05-dwarkadhish' || 'D05-shrinathji' || 'D05-balkrishna' => 'vaishnava',
          'D07' || 'D19' || 'D20' || 'D08' || 'D09' || 'D10' || 'D07-ambaji' || 'D07-bahucharaji' || 'D07-khodiyar' || 'D07-chamunda' || 'D07-mahakali' || 'D07-meldi' || 'D07-durga' => 'shakta',
          'D11' || 'D12' || 'D17' => 'navgrah',
          _ => 'other',
        };

    final isNew = (json['isNew'] as bool?) ??
        (id == 'D18' || id == 'D19' || id == 'D20');

    return DeityModel(
      id: id,
      parentId: parentId,
      gu: gu,
      gujlish: gujlish,
      hi: hi,
      sa: sa,
      mr: mr,
      bn: bn,
      ta: ta,
      te: te,
      en: en,
      count: json['count'] as int? ?? 0,
      icon: icon,
      family: family,
      isNew: isNew,
      imageUrl: imageUrl,
      avatarUrl: avatarUrl,
      mediaAssetId: mediaAssetId,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        if (parentId != null) 'parentId': parentId,
        'gu': gu,
        'gujlish': gujlish,
        if (hi != null) 'hi': hi,
        if (sa != null) 'sa': sa,
        if (mr != null) 'mr': mr,
        if (bn != null) 'bn': bn,
        if (ta != null) 'ta': ta,
        if (te != null) 'te': te,
        if (en != null) 'en': en,
        'count': count,
        'icon': icon,
        'family': family,
        'isNew': isNew,
        if (imageUrl != null) 'imageUrl': imageUrl,
        if (avatarUrl != null) 'avatarUrl': avatarUrl,
        if (mediaAssetId != null) 'mediaAssetId': mediaAssetId,
      };
}
