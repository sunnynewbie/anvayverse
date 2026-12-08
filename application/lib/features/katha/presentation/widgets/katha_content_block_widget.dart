import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../domain/entities/content_block.dart';
import 'katha_progressive_image.dart';

class KathaContentBlockWidget extends StatelessWidget {
  final KathaContentBlock block;
  final double fontSize;

  const KathaContentBlockWidget({
    super.key,
    required this.block,
    required this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    switch (block.type) {
      case ContentBlockType.heading:
        return Padding(
          padding: const EdgeInsets.only(top: 18, bottom: 8),
          child: Text(
            block.text ?? '',
            style: AppTypography.heroTitle.copyWith(
              fontSize: fontSize + 2,
              color: AppColors.saffronDark,
              height: 1.4,
            ),
          ),
        );

      case ContentBlockType.paragraph:
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Text(
            block.text ?? '',
            style: TextStyle(
              fontSize: fontSize,
              height: 1.6,
              color: AppColors.textPrimary,
              fontFamilyFallback: AppTypography.fontFallbacks,
            ),
          ),
        );

      case ContentBlockType.illustration:
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Semantics(
            image: true,
            label: block.altText ?? 'કથા ચિત્ર, Story illustration',
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.cardSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0A000000),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  KathaProgressiveImage(
                    assetUrl: block.assetUrl,
                    images: block.images,
                    altText: block.altText,
                    aspectRatio: 16 / 9,
                    fit: BoxFit.cover,
                  ),
                  if (block.caption != null && block.caption!.isNotEmpty) ...[
                    Container(
                      color: AppColors.pearlSurface,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      child: Text(
                        block.caption!,
                        style: AppTypography.cardSubtitle.copyWith(
                          fontSize: (fontSize - 5).clamp(10.0, 14.0),
                          fontStyle: FontStyle.italic,
                          color: AppColors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );

      case ContentBlockType.quote:
      case ContentBlockType.dialogue:
      case ContentBlockType.moral:
      case ContentBlockType.verse:
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.saffronLight.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(12),
            border: const Border(
              left: BorderSide(color: AppColors.saffron, width: 4),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '“${block.text ?? ''}”',
                style: TextStyle(
                  fontSize: fontSize - 1,
                  fontStyle: FontStyle.italic,
                  height: 1.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.saffronDark,
                  fontFamilyFallback: AppTypography.fontFallbacks,
                ),
              ),
              if (block.attribution != null) ...[
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    '— ${block.attribution!}',
                    style: TextStyle(
                      fontSize: (fontSize - 6).clamp(10.0, 13.0),
                      fontWeight: FontWeight.w500,
                      color: AppColors.textMuted,
                      fontFamilyFallback: AppTypography.fontFallbacks,
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
    }
  }
}
