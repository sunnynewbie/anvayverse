import 'package:material_ui/material_ui.dart';
import 'app_colors.dart';

abstract final class AppTypography {
  static const List<String> fontFallbacks = [
    'Nirmala UI',
    'Noto Sans Gujarati',
    'Noto Sans Devanagari',
    'Noto Sans Bengali',
    'Noto Sans Tamil',
    'Noto Sans Telugu',
    'Shruti',
    'Gujarati Sangam MN',
    'Mangal',
    'Latha',
    'Gautami',
    'Vrinda',
    'sans-serif',
  ];

  static const TextStyle topAuspiciousBar = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: AppColors.textOnAmber,
    letterSpacing: 0.2,
    fontFamilyFallback: fontFallbacks,
  );

  static const TextStyle headerTitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: 0.3,
    fontFamilyFallback: fontFallbacks,
  );

  static const TextStyle headerSubtitle = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w400,
    color: AppColors.textMuted,
    fontFamilyFallback: fontFallbacks,
  );

  static const TextStyle heroTitle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
    height: 1.3,
    fontFamilyFallback: fontFallbacks,
  );

  static const TextStyle heroSubtitle = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
    height: 1.4,
    fontFamilyFallback: fontFallbacks,
  );

  static const TextStyle sectionHeader = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: 0.1,
    fontFamilyFallback: fontFallbacks,
  );

  static const TextStyle cardTitle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.3,
    fontFamilyFallback: fontFallbacks,
  );

  static const TextStyle cardSubtitle = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w400,
    color: AppColors.textMuted,
    fontFamilyFallback: fontFallbacks,
  );

  static const TextStyle badgeText = TextStyle(
    fontSize: 9,
    fontWeight: FontWeight.w600,
    color: AppColors.saffron,
    fontFamilyFallback: fontFallbacks,
  );

  static const TextStyle navLabelActive = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    color: AppColors.saffron,
    fontFamilyFallback: fontFallbacks,
  );

  static const TextStyle navLabelInactive = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
    fontFamilyFallback: fontFallbacks,
  );

  // Stanza typography with dynamic sizing
  static TextStyle stanzaGujarati(double size) => TextStyle(
        fontSize: size,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
        height: 1.6,
        letterSpacing: 0.2,
        fontFamilyFallback: fontFallbacks,
      );

  static TextStyle stanzaIast(double size) => TextStyle(
        fontSize: size - 3,
        fontWeight: FontWeight.w400,
        fontStyle: FontStyle.italic,
        color: AppColors.saffron,
        height: 1.5,
        letterSpacing: 0.1,
        fontFamilyFallback: fontFallbacks,
      );
}

