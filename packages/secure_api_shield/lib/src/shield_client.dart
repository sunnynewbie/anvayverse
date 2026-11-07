import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart';

/// Core cryptographic client for ApiShield.
/// Handles HMAC-SHA256 signature generation and AES-256-GCM response decryption.
class ApiShieldClient {
  final String secret;
  final Key _key;
  final Encrypter _encrypter;
  final Random _secureRandom = Random.secure();

  ApiShieldClient({required this.secret})
      : _key = Key(Uint8List.fromList(sha256.convert(utf8.encode(secret)).bytes)),
        _encrypter = Encrypter(
          AES(
            Key(Uint8List.fromList(sha256.convert(utf8.encode(secret)).bytes)),
            mode: AESMode.gcm,
          ),
        );

  /// Generates a cryptographically random hex nonce
  String generateNonce([int length = 16]) {
    final values = List<int>.generate(length, (i) => _secureRandom.nextInt(256));
    return values.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  /// Computes HMAC-SHA256 request signature
  String computeSignature({
    required String method,
    required String path,
    required int timestamp,
    required String nonce,
  }) {
    final payload = '${method.toUpperCase()}:$path:$timestamp:$nonce';
    final hmac = Hmac(sha256, _key.bytes);
    return hmac.convert(utf8.encode(payload)).toString();
  }

  /// Returns the security headers required by the backend shield guard
  Map<String, String> getSecurityHeaders({
    required String method,
    required String path,
  }) {
    final timestamp = DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;
    final nonce = generateNonce(12);
    final signature = computeSignature(
      method: method,
      path: path,
      timestamp: timestamp,
      nonce: nonce,
    );

    return {
      'X-Shield-Signature': signature,
      'X-Shield-Timestamp': '$timestamp',
      'X-Shield-Nonce': nonce,
    };
  }

  /// Decrypts an AES-256-GCM shielded payload envelope
  dynamic decryptEnvelope(Map<String, dynamic> envelope) {
    if (envelope['shield'] != true || envelope['iv'] == null || envelope['data'] == null) {
      return envelope; // Not an encrypted envelope, return as-is
    }

    final iv = IV.fromBase64(envelope['iv'] as String);
    final cipherBase64 = envelope['data'] as String;

    final decryptedText = _encrypter.decrypt64(cipherBase64, iv: iv);
    try {
      return jsonDecode(decryptedText);
    } catch (_) {
      return decryptedText;
    }
  }

  /// Encrypts an object or string into an envelope (useful for secure requests/tests)
  Map<String, dynamic> encryptData(dynamic data) {
    final iv = IV.fromSecureRandom(12);
    final plaintext = data is String ? data : jsonEncode(data);
    final encrypted = _encrypter.encrypt(plaintext, iv: iv);

    return {
      'shield': true,
      'v': 1,
      'iv': iv.base64,
      'tag': '',
      'data': encrypted.base64,
    };
  }
}

