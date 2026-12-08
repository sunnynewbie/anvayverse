import 'package:material_ui/material_ui.dart';

/// "Paper Storybook" design tokens (docs/redesign/SPEC.md §1).
abstract final class AppColors {
  // Surfaces
  static const Color paper = Color(0xFFF6EEE1);
  static const Color card = Color(0xFFFFF9F0);
  static const Color line = Color(0xFFE2D3BC);
  static const Color lineStrong = Color(0xFFD8C7AD);
  static const Color chip = Color(0xFFEADFCB);
  static const Color track = Color(0xFFE8DAC4);

  // Text
  static const Color ink = Color(0xFF2A1E14);
  static const Color inkSoft = Color(0xFF4A3B2C);
  static const Color muted = Color(0xFF6B5845);

  // Saffron
  static const Color saffron = Color(0xFFB4531A);
  static const Color saffronText = Color(0xFFA8481A);
  static const Color saffronTint = Color(0xFFFBE3D1);
  static const Color onSaffronTint = Color(0xFF8F3D12);
  static const Color progress = Color(0xFFC8641E);

  // Forest
  static const Color forest = Color(0xFF2D5E3E);
  static const Color forestTint = Color(0xFFDCEBDF);
  static const Color onForestTint = Color(0xFF24502F);
  static const Color forestOnDark = Color(0xFFCFE3D3);

  static const Color switchOff = Color(0xFFCDBBA0);
  static const Color highlight = Color(0xFFF6D9A8);
  static const Color disagree = Color(0xFF7E3411);

  // Night (Betaal riddle)
  static const Color night = Color(0xFF1E1813);
  static const Color nightCard = Color(0xFF2A221B);
  static const Color nightLine = Color(0xFF4A3D30);
  static const Color nightText = Color(0xFFEFE3D0);
  static const Color nightAccent = Color(0xFFF0A868);

  // Names used by screens that are not rebuilt yet. They point at the paper
  // palette; remove them as those screens are replaced.
  static const Color pearlSurface = paper;
  static const Color cardSurface = card;
  static const Color cardAlt = Color(0xFFF1E7D6);
  static const Color border = line;
  static const Color borderAlt = lineStrong;
  static const Color saffronDark = onSaffronTint;
  static const Color saffronBright = progress;
  static const Color saffronLight = saffronTint;
  static const Color templeMaroon = disagree;
  static const Color textPrimary = ink;
  static const Color textSecondary = inkSoft;
  static const Color textMuted = muted;
  static const Color textOnSaffron = Color(0xFFFFFFFF);
  static const Color textOnAmber = Color(0xFFFFF8E7);
  static const Color onlineSuccess = forest;
  static const Color successBg = forestTint;
  static const Color offlineAmber = Color(0xFFD97706);
  static const Color destructive = Color(0xFFB91C1C);
}

/// Page colours for the story reader.
enum ReaderTheme {
  paper(AppColors.paper, AppColors.ink, AppColors.saffronText),
  sepia(Color(0xFFEBDDC2), Color(0xFF3B2A18), AppColors.onSaffronTint),
  night(AppColors.night, AppColors.nightText, AppColors.nightAccent);

  const ReaderTheme(this.background, this.text, this.accent);

  final Color background;
  final Color text;
  final Color accent;

  /// Cards and buttons on this page colour.
  Color get surface => switch (this) {
        paper => AppColors.card,
        sepia => const Color(0xFFF5EAD3),
        night => AppColors.nightCard,
      };

  Color get line => switch (this) {
        paper => AppColors.line,
        sepia => AppColors.lineStrong,
        night => AppColors.nightLine,
      };

  Color get muted => switch (this) {
        paper => AppColors.muted,
        sepia => const Color(0xFF5E4A35),
        night => const Color(0xFFBFAE97),
      };

  /// Forest, lightened where the page is dark.
  Color get success => this == night ? AppColors.forestOnDark : AppColors.forest;
}
