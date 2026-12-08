import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

class SacredShareService {
  static const MethodChannel _nativeChannel =
      MethodChannel('com.anvay.bhaktivaani/native_bridge');

  const SacredShareService();

  /// Controls the screen wake-lock using the native activity window flags
  Future<void> setWakelock(bool enabled) async {
    try {
      await _nativeChannel.invokeMethod('setWakelock', {'enabled': enabled});
    } catch (e) {
      debugPrint('Error toggling native wakelock: $e');
    }
  }

  /// Captures a RenderRepaintBoundary to high-resolution PNG bytes
  Future<Uint8List?> capturePng(GlobalKey boundaryKey) async {
    try {
      final boundary = boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return null;

      // High quality 3.0 pixel ratio generates 300+ DPI sharp export
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } catch (e) {
      debugPrint('Error capturing share card PNG: $e');
      return null;
    }
  }

  /// Writes PNG bytes to temporary application directory
  Future<File?> writeTempPng(Uint8List bytes, {String prefix = 'anvay_verse'}) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final file = File('${tempDir.path}/${prefix}_$timestamp.png');
      await file.writeAsBytes(bytes, flush: true);
      return file;
    } catch (e) {
      debugPrint('Error writing temp image file: $e');
      return null;
    }
  }

  /// Copies deep link / web fallback URL to device clipboard
  Future<void> copyLink(String url) async {
    await Clipboard.setData(ClipboardData(text: url));
  }

  /// Generic system share sheet for Instagram Feed, WhatsApp, Facebook, Telegram, etc.
  Future<void> shareGeneral({
    required File imageFile,
    required String text,
    String? subject,
  }) async {
    try {
      await _nativeChannel.invokeMethod('shareCard', {
        'filePath': imageFile.path,
        'text': text,
        'subject': subject ?? 'ANVAY (અન્વય) Sacred Devotional Card',
        'target': 'general',
      });
    } catch (e) {
      debugPrint('Error sharing via system share: $e');
    }
  }

  /// Shares directly to WhatsApp Status / Chats
  Future<void> shareToWhatsApp({
    required File imageFile,
    required String text,
  }) async {
    // Copy the link to clipboard so the user can easily paste if needed
    final urlRegex = RegExp(r'https?://[^\s]+');
    final match = urlRegex.firstMatch(text);
    if (match != null) {
      await copyLink(match.group(0)!);
    }

    try {
      await _nativeChannel.invokeMethod('shareCard', {
        'filePath': imageFile.path,
        'text': text,
        'target': 'whatsapp',
      });
    } catch (e) {
      debugPrint('Error sharing to WhatsApp: $e');
    }
  }

  /// Shares card to Instagram Stories with interactive deep link copied to clipboard
  Future<void> shareToInstagramStories({
    required File imageFile,
    required String contentUrl,
  }) async {
    // Copy deep link to clipboard for the Story Link Sticker
    await copyLink(contentUrl);

    try {
      await _nativeChannel.invokeMethod('shareCard', {
        'filePath': imageFile.path,
        'contentUrl': contentUrl,
        'text': 'ANVAY • અન્વય — $contentUrl',
        'target': 'instagram',
      });
    } catch (e) {
      debugPrint('Error sharing to Instagram Stories: $e');
    }
  }
}
