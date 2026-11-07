import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';
import '../network/api_endpoints.dart';
import '../network/dio_client.dart';

/// Privacy-Preserving Devotee Telemetry Service
///
/// Adheres strictly to the Devotee Privacy Pledge:
/// - Zero PII (No names, phone numbers, emails, IP addresses, or advertising IDs)
/// - Zero Trackers / Third-party SDKs
/// - Anonymous event counters for reliability, engagement, and reach verification
abstract class AppAnalyticsService {
  Future<void> initSessionAndCheckFirstInstall();
  Future<void> trackEvent(
    String eventName, {
    String category = 'app',
    Map<String, dynamic>? metadata,
  });
  Future<void> trackWorkView(String slug, {String? category, String? title});
  Future<void> trackSearch(String query, {int resultCount = 0});
  Future<void> trackLanguageChange(String fromLanguage, String toLanguage);
}

class AppAnalyticsServiceImpl implements AppAnalyticsService {
  static const String _kPrefFirstInstallLogged = 'bhakti_vani_telemetry_install_logged';
  final DioClient _dioClient;

  AppAnalyticsServiceImpl({required DioClient dioClient}) : _dioClient = dioClient;

  String _detectPlatform() {
    if (kIsWeb) return 'web';
    try {
      if (Platform.isAndroid) return 'android';
      if (Platform.isIOS) return 'ios';
      if (Platform.isWindows) return 'windows';
      if (Platform.isMacOS) return 'macos';
      if (Platform.isLinux) return 'linux';
    } catch (_) {}
    return 'mobile';
  }

  @override
  Future<void> initSessionAndCheckFirstInstall() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final hasLoggedInstall = prefs.getBool(_kPrefFirstInstallLogged) ?? false;

      if (!hasLoggedInstall) {
        await trackEvent(
          'app_install',
          category: 'lifecycle',
          metadata: {
            'first_run': true,
            'source': 'direct_apk',
          },
        );
        await prefs.setBool(_kPrefFirstInstallLogged, true);
      }

      await trackEvent(
        'app_open',
        category: 'lifecycle',
        metadata: {
          'version': '1.0.0+1',
        },
      );
    } catch (e) {
      debugPrint('[Analytics] initSession error: $e');
    }
  }

  @override
  Future<void> trackEvent(
    String eventName, {
    String category = 'app',
    Map<String, dynamic>? metadata,
  }) async {
    // Non-blocking fire-and-forget
    try {
      final payload = {
        'eventName': eventName,
        'category': category,
        'platform': _detectPlatform(),
        'metadata': metadata ?? {},
      };

      // Dispatched with a short timeout to never hinder devotional UX
      _dioClient.dio
          .post(
            ApiEndpoints.events,
            data: payload,
          )
          .catchError((err) {
            debugPrint('[Analytics] Ping error (non-fatal): $err');
            return null as dynamic;
          });
    } catch (e) {
      debugPrint('[Analytics] Dispatch error: $e');
    }
  }

  @override
  Future<void> trackWorkView(String slug, {String? category, String? title}) async {
    await trackEvent(
      'work_opened',
      category: category ?? 'devotion',
      metadata: {
        'slug': slug,
        if (title != null) 'title': title,
      },
    );
  }

  @override
  Future<void> trackSearch(String query, {int resultCount = 0}) async {
    if (query.trim().isEmpty) return;
    await trackEvent(
      'search_performed',
      category: 'search',
      metadata: {
        'query_length': query.trim().length,
        'result_count': resultCount,
      },
    );
  }

  @override
  Future<void> trackLanguageChange(String fromLanguage, String toLanguage) async {
    await trackEvent(
      'language_changed',
      category: 'preferences',
      metadata: {
        'from': fromLanguage,
        'to': toLanguage,
      },
    );
  }
}

