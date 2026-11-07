import 'package:equatable/equatable.dart';

class DeityEntity extends Equatable {
  final String id;
  final String? parentId;
  final String gu;
  final String gujlish;
  final String? hi;
  final String? sa;
  final String? mr;
  final String? bn;
  final String? ta;
  final String? te;
  final String? en;
  final int count;
  final String icon;
  final String family; // 'shaiva' | 'vaishnava' | 'shakta' | 'navgrah' | 'other'
  final bool isNew;
  final String? imageUrl;
  final String? avatarUrl;
  final String? mediaAssetId;

  const DeityEntity({
    required this.id,
    this.parentId,
    required this.gu,
    required this.gujlish,
    this.hi,
    this.sa,
    this.mr,
    this.bn,
    this.ta,
    this.te,
    this.en,
    this.count = 0,
    required this.icon,
    required this.family,
    this.isNew = false,
    this.imageUrl,
    this.avatarUrl,
    this.mediaAssetId,
  });

  /// Returns localized deity name matching the active language code
  String nameForLocale(String languageCode) {
    switch (languageCode) {
      case 'hi':
        return (hi != null && hi!.isNotEmpty) ? hi! : gujlish;
      case 'sa':
        return (sa != null && sa!.isNotEmpty) ? sa! : ((hi != null && hi!.isNotEmpty) ? hi! : gujlish);
      case 'mr':
        return (mr != null && mr!.isNotEmpty) ? mr! : ((hi != null && hi!.isNotEmpty) ? hi! : gujlish);
      case 'bn':
        return (bn != null && bn!.isNotEmpty) ? bn! : gujlish;
      case 'ta':
        return (ta != null && ta!.isNotEmpty) ? ta! : gujlish;
      case 'te':
        return (te != null && te!.isNotEmpty) ? te! : gujlish;
      case 'gu':
        return gu;
      case 'en':
      default:
        return (en != null && en!.isNotEmpty) ? en! : (gujlish.isNotEmpty ? gujlish : gu);
    }
  }

  @override
  List<Object?> get props => [
        id,
        parentId,
        gu,
        gujlish,
        hi,
        sa,
        mr,
        bn,
        ta,
        te,
        en,
        count,
        icon,
        family,
        isNew,
        imageUrl,
        avatarUrl,
        mediaAssetId,
      ];
}
