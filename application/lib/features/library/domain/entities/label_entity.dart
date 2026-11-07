import 'package:equatable/equatable.dart';

class LabelEntity extends Equatable {
  final String gu;
  final String gujlish;
  final String? hi;
  final String? sa;
  final String? mr;
  final String? bn;
  final String? ta;
  final String? te;
  final String? en;

  const LabelEntity({
    required this.gu,
    required this.gujlish,
    this.hi,
    this.sa,
    this.mr,
    this.bn,
    this.ta,
    this.te,
    this.en,
  });

  /// Returns localized text matching the active language code with fallback to gu/gujlish
  String forLocale(String languageCode) {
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
  List<Object?> get props => [gu, gujlish, hi, sa, mr, bn, ta, te, en];
}

