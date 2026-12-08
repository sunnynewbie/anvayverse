class ApiEndpoints {
  const ApiEndpoints._();

  /// Live Production API on Vercel
  static const String liveBaseUrl = 'https://bhajanscapper.vercel.app';

  /// Local Development Fallbacks
  static const String localAndroidEmulatorUrl = 'http://10.0.2.2:6500';
  static const String localHostUrl = 'http://localhost:6500';

  /// Default API base URL targeting the Live Vercel deployment.
  /// Can be overridden at build/run time via:
  ///   flutter run --dart-define=API_BASE_URL=http://localhost:6500
  static String get defaultBaseUrl {
    const fromEnv = String.fromEnvironment('API_BASE_URL');
    if (fromEnv.isNotEmpty) {
      return fromEnv;
    }
    return liveBaseUrl;
  }

  // Endpoints
  static const String health = '/api/health';
  static const String works = '/api/works';
  static const String deities = '/api/deities';
  static const String forms = '/api/forms';
  static const String occasions = '/api/occasions';
  static const String rightsRegister = '/api/rightsRegister';
  static const String contentVersions = '/api/contentVersions';
  static const String mediaAssets = '/api/media_assets';
  static const String languages = '/api/languages';
  static const String events = '/api/events';
  static const String shieldHandshake = '/api/shield/handshake';

  // KATHA Embedded Storytelling Endpoints
  static const String kathaUniverses = '/api/katha/universes';
  static const String kathaStories = '/api/katha/stories';
  static const String kathaSegments = '/api/katha/segments';
  static const String kathaFeed = '/api/katha/feed';
  static const String kathaSearch = '/api/katha/search';
  static const String kathaReports = '/api/katha/reports';

  /// Sanitizes URL path segments to prevent path traversal or injection.
  static String sanitizePathSegment(String input) {
    final sanitized = input.replaceAll(RegExp(r'[\.\/\\\s]'), '');
    return Uri.encodeComponent(sanitized);
  }

  static String workBySlug(String slug) => '/api/works/${sanitizePathSegment(slug)}';
  static String deityById(String id) => '/api/deities/${sanitizePathSegment(id)}';
  static String formById(String id) => '/api/forms/${sanitizePathSegment(id)}';
  static String occasionById(String id) => '/api/occasions/${sanitizePathSegment(id)}';
  static String rightsBySlug(String slug) => '/api/rightsRegister/${sanitizePathSegment(slug)}';
  static String mediaAssetById(String id) => '/api/media_assets/${sanitizePathSegment(id)}';
  static String deityRawSources(String id) => '/api/deities/${sanitizePathSegment(id)}/raw_sources';
  static String formRawSources(String id) => '/api/forms/${sanitizePathSegment(id)}/raw_sources';
  static String languageByCode(String code) => '/api/languages/${sanitizePathSegment(code)}';
  static String languageTranslations(String code) => '/api/languages/${sanitizePathSegment(code)}/translations';

  // KATHA Dynamic Parameterized Routes
  static String kathaUniverseById(String id) => '/api/katha/universes/${sanitizePathSegment(id)}';
  static String kathaStoryById(String id) => '/api/katha/stories/${sanitizePathSegment(id)}';
  static String kathaStorySegments(String storyId) => '/api/katha/stories/${sanitizePathSegment(storyId)}/segments';
  static String kathaSegmentById(String id) => '/api/katha/segments/${sanitizePathSegment(id)}';
}
