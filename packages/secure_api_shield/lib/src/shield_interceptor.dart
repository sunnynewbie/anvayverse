import 'package:dio/dio.dart';
import 'shield_client.dart';

/// Transparent Dio Interceptor that automatically signs outbound requests
/// and decrypts AES-256-GCM shielded responses in RAM.
class ApiShieldInterceptor extends Interceptor {
  final ApiShieldClient client;
  final bool enabled;

  ApiShieldInterceptor({
    required this.client,
    this.enabled = true,
  });

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (!enabled) {
      return handler.next(options);
    }

    try {
      final headers = client.getSecurityHeaders(
        method: options.method,
        path: options.uri.path,
      );
      options.headers.addAll(headers);
    } catch (e) {
      // Do not block request if signing encounters error in edge conditions
    }

    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (!enabled) {
      return handler.next(response);
    }

    final isEncryptedHeader = response.headers.value('x-shield-encrypted') == '1';
    final isEncryptedData = response.data is Map && (response.data as Map)['shield'] == true;

    if (isEncryptedHeader || isEncryptedData) {
      try {
        final Map<String, dynamic> envelope = response.data is Map<String, dynamic>
            ? response.data as Map<String, dynamic>
            : Map<String, dynamic>.from(response.data as Map);

        final decrypted = client.decryptEnvelope(envelope);
        response.data = decrypted;
      } catch (err) {
        // If decryption fails, pass along or let handler proceed
      }
    }

    handler.next(response);
  }
}

