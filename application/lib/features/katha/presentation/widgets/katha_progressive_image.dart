import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/network/api_endpoints.dart';

class KathaProgressiveImage extends StatelessWidget {
  final String? assetUrl;
  final Map<String, dynamic>? images;
  final String? altText;
  final double? aspectRatio;
  final BoxFit fit;
  final BorderRadiusGeometry? borderRadius;

  const KathaProgressiveImage({
    super.key,
    this.assetUrl,
    this.images,
    this.altText,
    this.aspectRatio = 16 / 9,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  String? get _resolvedSource {
    // 1. Prefer fullWebp, then fullJpg, then assetUrl (supports both camelCase and snake_case)
    final candidate = (images?['fullWebp'] ?? images?['full_webp']) as String? ??
        (images?['fullJpg'] ?? images?['full_jpg'] ?? images?['fullJpeg'] ?? images?['full_jpeg']) as String? ??
        assetUrl;
    if (candidate == null) return null;
    var trimmed = candidate.trim();
    if (trimmed.isEmpty) return null;

    // Normalize any legacy un-slugged variant keys to verified anchor sprites
    trimmed = trimmed
        .replaceAll('the_monkey_and_the_wedge', 'monkey')
        .replaceAll('the_jackal_and_the_war_drum', 'jackal')
        .replaceAll('the_cunning_hare_and_the_lion', 'hare')
        .replaceAll('the_blue_jackal', 'blue_jackal')
        .replaceAll('the_loyal_mongoose', 'mongoose')
        .replaceAll('the_lion_makers', 'subuddhi');

    return trimmed;
  }

  bool _isLocalAsset(String path) {
    if (path.startsWith('http://') || path.startsWith('https://')) return false;
    final normalized = path.startsWith('/') ? path.substring(1) : path;
    if (normalized.startsWith('assets/') || normalized.startsWith('data/')) return true;
    return false;
  }

  String _cleanAssetPath(String path) {
    var p = path.startsWith('/') ? path.substring(1) : path;
    if (!p.startsWith('assets/')) {
      p = 'assets/$p';
    }
    return p;
  }

  String? get _lqip => (images?['lqip'] ?? images?['placeholder']) as String?;

  @override
  Widget build(BuildContext context) {
    final source = _resolvedSource;
    final lqipStr = _lqip;

    Widget imageBox = Container(
      clipBehavior: borderRadius != null ? Clip.antiAlias : Clip.none,
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: borderRadius,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Layer 1: Instant LQIP Base64 Blurred Silhouette (0ms load)
          if (lqipStr != null && lqipStr.isNotEmpty)
            _buildLqipPlaceholder(lqipStr),

          // Layer 2: Asset or CDN Network Image with Smooth Cross-Fade
          if (source != null && source.isNotEmpty)
            _buildImage(source)
          else
            _buildErrorFallback(),
        ],
      ),
    );

    if (aspectRatio != null) {
      return AspectRatio(
        aspectRatio: aspectRatio!,
        child: imageBox,
      );
    }
    return imageBox;
  }

  Widget _buildLqipPlaceholder(String lqipDataUri) {
    try {
      final base64Bytes = lqipDataUri.contains(',')
          ? lqipDataUri.split(',').last
          : lqipDataUri;
      final bytes = base64Decode(base64Bytes);

      return ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Image.memory(
          bytes,
          fit: fit,
          gaplessPlayback: true,
        ),
      );
    } catch (_) {
      return Container(color: AppColors.cardAlt);
    }
  }

  Widget _buildImage(String source) {
    if (_isLocalAsset(source)) {
      final assetPath = _cleanAssetPath(source);
      return Image.asset(
        assetPath,
        fit: fit,
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
          if (wasSynchronouslyLoaded || frame != null) {
            return AnimatedOpacity(
              opacity: frame == null ? 0.0 : 1.0,
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              child: child,
            );
          }
          return const SizedBox.shrink();
        },
        errorBuilder: (context, error, stackTrace) {
          // If local asset failed, fallback to remote network
          final netUrl = source.startsWith('http')
              ? source
              : '${ApiEndpoints.defaultBaseUrl}/${source.startsWith('/') ? source.substring(1) : source}';
          return Image.network(
            netUrl,
            fit: fit,
            errorBuilder: (ctx, err, st) => _buildErrorFallback(),
          );
        },
      );
    }

    final url = (source.startsWith('http://') || source.startsWith('https://'))
        ? source
        : '${ApiEndpoints.defaultBaseUrl}/${source.startsWith('/') ? source.substring(1) : source}';

    return Image.network(
      url,
      fit: fit,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded || frame != null) {
          return AnimatedOpacity(
            opacity: frame == null ? 0.0 : 1.0,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            child: child,
          );
        }
        return const SizedBox.shrink();
      },
      errorBuilder: (context, error, stackTrace) => _buildErrorFallback(),
    );
  }

  Widget _buildErrorFallback() {
    return Container(
      color: AppColors.cardAlt,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxHeight < 80 || constraints.maxWidth < 80;
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(4.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.auto_stories,
                    size: isCompact ? 22 : 36,
                    color: AppColors.saffron,
                  ),
                  if (!isCompact && altText != null && altText!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        altText!,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                          fontStyle: FontStyle.italic,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
