# secure_api_shield

Production-grade client API shield for Flutter / Dart with AES-256-GCM response decryption, HMAC request signing, and transparent Dio interceptor.

## Features
- **AES-256-GCM Response Decryption**: Decrypts shielded payloads in RAM. Network sniffers and proxy tools only see encrypted ciphertext.
- **HMAC-SHA256 Request Signing**: Automatically signs every request with timestamps and nonces to prevent unauthorized API reuse and replay attacks.
- **Transparent Dio Interceptor**: Plugs into any existing Dio client in 2 lines of code with zero modifications required in your repositories, data sources, models, or UI.

## Usage in Any Flutter Project
```dart
import 'package:dio/dio.dart';
import 'package:secure_api_shield/secure_api_shield.dart';

final shieldClient = ApiShieldClient(secret: 'your_master_secret_key');
final dio = Dio();

// Attach the shield interceptor
dio.interceptors.add(ApiShieldInterceptor(client: shieldClient));

// Use dio as normal! Outbound requests are signed, and encrypted responses are decrypted in RAM:
final response = await dio.get('https://api.example.com/api/works');
print(response.data); // Pure decrypted JSON Map
```

