import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../shared/widgets/paper/paper.dart';
import 'katha_progressive_image.dart';

/// A small rounded picture; decorative, as the text beside it names it.
class KathaThumb extends StatelessWidget {
  const KathaThumb({
    super.key,
    required this.width,
    required this.url,
    this.images,
    this.version,
    this.radius = 10,
  });

  /// The height follows at 16:9.
  final double width;
  final String? url;
  final Map<String, dynamic>? images;
  final int? version;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: KathaProgressiveImage(assetUrl: url, images: images, version: version),
        ),
      ),
    );
  }
}

/// A tappable card: picture, an optional eyebrow, a title and a line under it.
class KathaStoryRow extends StatelessWidget {
  const KathaStoryRow({
    super.key,
    required this.thumb,
    required this.title,
    required this.onTap,
    this.eyebrow,
    this.meta = '',
    this.trailing,
    this.titleLines = 1,
  });

  final Widget thumb;
  final String title;
  final String? eyebrow;
  final String meta;
  final Widget? trailing;
  final int titleLines;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PaperCard(
      radius: 16,
      padding: const EdgeInsets.all(8),
      onTap: onTap,
      child: Row(
        spacing: 12,
        children: [
          thumb,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (eyebrow != null)
                  Text(
                    eyebrow!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body(
                      12,
                      weight: FontWeight.w700,
                      color: AppColors.forest,
                    ),
                  ),
                Text(
                  title,
                  maxLines: titleLines,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body(15, weight: FontWeight.w700, height: 1.3),
                ),
                if (meta.isNotEmpty)
                  Text(
                    meta,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.meta(),
                  ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
