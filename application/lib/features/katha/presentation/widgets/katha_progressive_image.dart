import 'dart:convert';
import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/network/api_endpoints.dart';

/// Production-hardened progressive image component using CachedNetworkImage.
///
/// Features:
/// 1. Remote CDN Network Streaming: Images are streamed from the live Vercel CDN.
/// 2. Disk & RAM Caching: Images are persisted on device storage to prevent repeated redownloads.
/// 3. Cache Invalidation for Same URL / Updated Content:
///    Supports dynamic [version] or [cacheKey]. When an image on the server is updated
///    while retaining the identical URL, updating the version increments both the request
///    URL cache-buster query (?v=X) and the device cache key, forcing an instant refresh
///    from the CDN and invalidating stale disk cache.
/// 4. 0ms LQIP Blurred Silhouette: While high-res art streams in, renders instant Base64 LQIP.
/// 5. Responsive Overflow-Free Fallback: Gracefully displays card placeholder if offline.
class KathaProgressiveImage extends StatelessWidget {
  final String? assetUrl;
  final Map<String, dynamic>? images;
  final String? altText;
  final double? aspectRatio;
  final BoxFit fit;
  final BorderRadiusGeometry? borderRadius;
  final dynamic version;
  final String? cacheKey;

  const KathaProgressiveImage({
    super.key,
    this.assetUrl,
    this.images,
    this.altText,
    this.aspectRatio = 16 / 9,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.version,
    this.cacheKey,
  });

  /// Resolves the candidate image path from responsive maps or assetUrl
  String? get _resolvedSource {
    final candidate = (images?['fullWebp'] ?? images?['full_webp']) as String? ??
        (images?['fullJpg'] ?? images?['full_jpg'] ?? images?['fullJpeg'] ?? images?['full_jpeg']) as String? ??
        assetUrl;
    if (candidate == null) return null;
    final trimmed = candidate.trim();
    if (trimmed.isEmpty) return null;
    return trimmed;
  }

  /// Automatically discovers version from entity metadata or images map
  dynamic get _effectiveVersion {
    return version ??
        images?['contentVersion'] ??
        images?['version'] ??
        images?['v'] ??
        images?['updatedAt'];
  }

  /// Resolves full CDN URL
  String _buildFullUrl(String source) {
    if (source.startsWith('http://') || source.startsWith('https://')) {
      return source;
    }
    final cleanPath = source.startsWith('/') ? source.substring(1) : source;
    return '${ApiEndpoints.defaultBaseUrl}/$cleanPath';
  }

  /// Raise this whenever pictures are redrawn without changing their file name.
  ///
  /// The server sends every picture with a one-year `immutable` cache header,
  /// and a story's `contentVersion` is not always raised when its art changes
  /// (the Ancient Wisdom, Hitopadesha and Jataka art was redrawn at version 1).
  /// A phone that already holds the old picture would keep it for good; a new
  /// revision gives every picture a new cache key and URL, so it is fetched again.
  ///
  /// 2: the paper-diorama art redrawn after v0.11 (829 files).
  static const int artRevision = 2;

  /// The picture's address, with a revision (and the content version when there
  /// is one) so that a changed picture is not served from a cache.
  String _buildRequestUrl(String baseUrl, dynamic v) => _withRevision(baseUrl, v);

  static String _withRevision(String baseUrl, dynamic v) {
    final separator = baseUrl.contains('?') ? '&' : '?';
    return '$baseUrl$separator${v == null ? '' : 'v=$v&'}r=$artRevision';
  }

  /// Device disk cache key, so that identical URLs with changed content are
  /// downloaded again.
  String _buildEffectiveCacheKey(String baseUrl, dynamic v) =>
      cacheKey != null ? '$cacheKey@r=$artRevision' : _revisionKey(baseUrl, v);

  static String _revisionKey(String baseUrl, dynamic v) =>
      '$baseUrl@${v == null ? '' : 'v=$v@'}r=$artRevision';

  String? get _lqip => (images?['lqip'] ?? images?['placeholder']) as String?;

  /// Where this picture is fetched from and cached under, so it can be
  /// downloaded ahead of being shown.
  static ({String url, String key})? cacheSource({
    String? assetUrl,
    Map<String, dynamic>? images,
    dynamic version,
  }) {
    final image =
        KathaProgressiveImage(assetUrl: assetUrl, images: images, version: version);
    final source = image._resolvedSource;
    if (source == null) return null;
    final base = image._buildFullUrl(source);
    final v = image._effectiveVersion;
    return (
      url: image._buildRequestUrl(base, v),
      key: image._buildEffectiveCacheKey(base, v),
    );
  }

  /// Programmatic eviction of an image from device cache (useful on pull-to-refresh)
  static Future<void> evict(String source, {dynamic version, String? cacheKey}) async {
    final cleanPath = source.startsWith('/') ? source.substring(1) : source;
    final baseUrl = source.startsWith('http') ? source : '${ApiEndpoints.defaultBaseUrl}/$cleanPath';
    final effectiveKey =
        cacheKey != null ? '$cacheKey@r=$artRevision' : _revisionKey(baseUrl, version);
    await CachedNetworkImage.evictFromCache(effectiveKey);
    await CachedNetworkImage.evictFromCache(baseUrl);
  }

  @override
  Widget build(BuildContext context) {
    final source = _resolvedSource;
    final lqipStr = _lqip;

    Widget imageBox = Container(
      clipBehavior: borderRadius != null ? Clip.antiAlias : Clip.none,
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: borderRadius,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Layer 1: Instant LQIP Base64 Blurred Silhouette (0ms load)
          if (lqipStr != null && lqipStr.isNotEmpty)
            _buildLqipPlaceholder(lqipStr),

          // Layer 2: Cached Network Image with Smooth Cross-Fade
          if (source != null && source.isNotEmpty)
            _buildCachedImage(source)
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

  Widget _buildCachedImage(String source) {
    final baseUrl = _buildFullUrl(source);
    final v = _effectiveVersion;
    final requestUrl = _buildRequestUrl(baseUrl, v);
    final effectiveKey = _buildEffectiveCacheKey(baseUrl, v);

    return CachedNetworkImage(
      imageUrl: requestUrl,
      cacheKey: effectiveKey,
      fit: fit,
      fadeInDuration: const Duration(milliseconds: 250),
      fadeOutDuration: const Duration(milliseconds: 150),
      placeholder: (context, url) => (images?['lqip'] != null)
          ? _buildLqipPlaceholder(images!['lqip'] as String)
          : Container(color: AppColors.cardAlt),
      errorWidget: (context, url, error) => _buildErrorFallback(),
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
                          color: AppColors.inkSoft,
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
