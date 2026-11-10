import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/network/api_endpoints.dart';

class KathaProgressiveImage extends StatelessWidget {
  final String? assetUrl;
  final Map<String, dynamic>? images;
  final String? altText;
  final double aspectRatio;
  final BoxFit fit;

  const KathaProgressiveImage({
    super.key,
    this.assetUrl,
    this.images,
    this.altText,
    this.aspectRatio = 16 / 9,
    this.fit = BoxFit.cover,
  });

  String? get _resolvedUrl {
    // 1. Prefer fullWebp, then fullJpg, then assetUrl
    final path = images?['fullWebp'] as String? ??
        images?['fullJpg'] as String? ??
        assetUrl;
    if (path == null || path.isEmpty) return null;

    // 2. If relative path starting with '/', prepend base API/CDN URL
    if (path.startsWith('/')) {
      return '${ApiEndpoints.defaultBaseUrl}$path';
    }
    return path;
  }

  String? get _lqip => images?['lqip'] as String?;

  @override
  Widget build(BuildContext context) {
    final targetUrl = _resolvedUrl;
    final lqipStr = _lqip;

    return AspectRatio(
      aspectRatio: aspectRatio,
      child: Container(
        color: AppColors.cardSurface,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Layer 1: Instant LQIP Base64 Blurred Silhouette (0ms load)
            if (lqipStr != null && lqipStr.isNotEmpty)
              _buildLqipPlaceholder(lqipStr),

            // Layer 2: Full CDN Network Image with Smooth Cross-Fade
            if (targetUrl != null)
              _buildFullImage(targetUrl)
            else if (assetUrl != null && assetUrl!.startsWith('assets/'))
              Image.asset(
                assetUrl!,
                fit: fit,
                errorBuilder: (context, error, stackTrace) => _buildErrorFallback(),
              )
            else
              _buildErrorFallback(),
          ],
        ),
      ),
    );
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

  Widget _buildFullImage(String url) {
    if (url.startsWith('assets/')) {
      return Image.asset(
        url,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => _buildErrorFallback(),
      );
    }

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
      errorBuilder: (context, error, stackTrace) {
        // Fallback to local asset if network/CDN fails
        if (assetUrl != null && assetUrl!.startsWith('assets/')) {
          return Image.asset(assetUrl!, fit: fit);
        }
        return _buildErrorFallback();
      },
    );
  }

  Widget _buildErrorFallback() {
    return Container(
      color: AppColors.cardAlt,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.auto_stories, size: 36, color: AppColors.saffron),
            if (altText != null && altText!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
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
  }
}
