import 'dart:io' show HttpClient, SecurityContext;
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart' show kIsWeb, kReleaseMode, debugPrint;
import 'package:secure_api_shield/secure_api_shield.dart';
import 'api_endpoints.dart';

/// Hardened Dio HTTP Client with strict SSL/TLS, timeouts, and sanitized headers.
class DioClient {
  final Dio dio;
  final ApiShieldClient? shieldClient;

  DioClient({
    String? baseUrl,
    String? authToken,
    Dio? customDio,
    ApiShieldClient? shieldClient,
  })  : shieldClient = shieldClient ??
            // No literal default secret here: any string hardcoded in this public repo is
            // effectively public, since it ships straight into the compiled APK. The real
            // secret must be injected at build time via --dart-define=API_SHIELD_SECRET=...
            ApiShieldClient(
              secret: const String.fromEnvironment('API_SHIELD_SECRET'),
            ),
        dio = customDio ??
            Dio(
              BaseOptions(
                baseUrl: baseUrl ?? ApiEndpoints.defaultBaseUrl,
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 15),
                sendTimeout: const Duration(seconds: 15),
                headers: {
                  'Accept': 'application/json',
                  'Content-Type': 'application/json',
                  'X-Requested-With': 'AnvayMobileApp',
                  'Accept-Language': 'en',
                },
                responseType: ResponseType.json,
              ),
            ) {
    _configureSecurityAdapter();
    _initInterceptors(authToken);
  }

  /// Dynamically updates the Accept-Language HTTP header across all network calls.
  void setLanguage(String languageCode) {
    dio.options.headers['Accept-Language'] = languageCode;
  }

  /// Configures strict TLS/SSL validation on native mobile platforms (Android/iOS).
  void _configureSecurityAdapter() {
    if (!kIsWeb) {
      try {
        dio.httpClientAdapter = IOHttpClientAdapter(
          createHttpClient: () {
            final client = HttpClient(context: SecurityContext.defaultContext);
            // Strict certificate verification: NEVER accept invalid or untrusted certs
            client.badCertificateCallback = (cert, host, port) {
              // Reject self-signed/invalid certs in release mode to prevent MITM attacks
              if (kReleaseMode) {
                return false;
              }
              // In debug local testing with loopback addresses only, allow dev emulator host
              if (host == '10.0.2.2' || host == '127.0.0.1' || host == 'localhost') {
                return true;
              }
              return false;
            };
            return client;
          },
        );
      } catch (e) {
        if (!kReleaseMode) {
          debugPrint('SSL adapter configuration notice: $e');
        }
      }
    }
  }

  void _initInterceptors(String? authToken) {
    if (shieldClient != null) {
      dio.interceptors.add(ApiShieldInterceptor(client: shieldClient!));
    }

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // Attach authorization header if an explicit token is provided
          if (authToken != null && authToken.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $authToken';
          }

          // Strip sensitive tokens from logs in production
          if (!kReleaseMode) {
            debugPrint('[API REQUEST] ${options.method} ${options.uri}');
          }
          return handler.next(options);
        },
        onResponse: (response, handler) {
          if (!kReleaseMode) {
            debugPrint('[API RESPONSE] ${response.statusCode} ${response.requestOptions.path}');
          }
          return handler.next(response);
        },
        onError: (DioException error, handler) {
          // Log sanitized error without leaking internal server architecture details
          if (!kReleaseMode) {
            debugPrint('[API ERROR] ${error.response?.statusCode}: ${error.type}');
          }
          return handler.next(error);
        },
      ),
    );
  }
}
