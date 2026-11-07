import 'package:dio/dio.dart';
import 'package:test/test.dart';
import 'package:secure_api_shield/secure_api_shield.dart';

void main() {
  const testSecret = 'bhaktivani_secure_master_key_2026_xyz';
  late ApiShieldClient client;

  setUp(() {
    client = ApiShieldClient(secret: testSecret);
  });

  group('ApiShieldClient Unit Tests', () {
    test('Encrypt and decrypt roundtrip matches original data', () {
      final sample = {
        'id': 'jai-adhya-shakti',
        'title': {'en': 'Jai Adhya Shakti', 'gu': 'જય આદ્યા શક્તિ'},
        'views': 45000,
      };

      final envelope = client.encryptData(sample);
      expect(envelope['shield'], isTrue);
      expect(envelope['iv'], isNotEmpty);
      expect(envelope['data'], isNotEmpty);

      final decrypted = client.decryptEnvelope(envelope);
      expect(decrypted, equals(sample));
    });

    test('Generates valid security headers with signature, timestamp, nonce', () {
      final headers = client.getSecurityHeaders(
        method: 'GET',
        path: '/api/works',
      );

      expect(headers.containsKey('X-Shield-Signature'), isTrue);
      expect(headers.containsKey('X-Shield-Timestamp'), isTrue);
      expect(headers.containsKey('X-Shield-Nonce'), isTrue);
      expect(headers['X-Shield-Signature']!.length, equals(64)); // 32-byte hex = 64 chars
    });

    test('Non-encrypted payloads pass through untouched', () {
      final plainData = {'status': 'ok'};
      final result = client.decryptEnvelope(plainData);
      expect(result, equals(plainData));
    });
  });

  group('ApiShieldInterceptor Tests', () {
    test('onRequest attaches security headers', () async {
      final interceptor = ApiShieldInterceptor(client: client);
      final options = RequestOptions(path: '/api/works', method: 'GET');

      var nextCalled = false;
      interceptor.onRequest(
        options,
        RequestInterceptorHandler(),
      );

      expect(options.headers.containsKey('X-Shield-Signature'), isTrue);
      expect(options.headers.containsKey('X-Shield-Timestamp'), isTrue);
      expect(options.headers.containsKey('X-Shield-Nonce'), isTrue);
    });

    test('onResponse transparently decrypts shielded envelope in place', () {
      final interceptor = ApiShieldInterceptor(client: client);
      final payload = {'greeting': 'Om Namah Shivaya', 'code': 108};
      final envelope = client.encryptData(payload);

      final response = Response(
        requestOptions: RequestOptions(path: '/api/works'),
        data: envelope,
        headers: Headers.fromMap({
          'x-shield-encrypted': ['1'],
        }),
      );

      var nextCalled = false;
      interceptor.onResponse(
        response,
        ResponseInterceptorHandler(),
      );

      expect(response.data, equals(payload));
    });
  });
}
