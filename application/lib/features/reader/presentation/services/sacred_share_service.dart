import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class SacredShareService {
  const SacredShareService();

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
  Future<ShareResult?> shareGeneral({
    required File imageFile,
    required String text,
    String? subject,
  }) async {
    try {
      final xFile = XFile(imageFile.path, mimeType: 'image/png');
      return await Share.shareXFiles(
        [xFile],
        text: text,
        subject: subject ?? 'ANVAY (અન્વય) Sacred Devotional Card',
      );
    } catch (e) {
      debugPrint('Error sharing via system share: $e');
      return null;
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
      // Use system share with image and WhatsApp caption pre-filled
      final xFile = XFile(imageFile.path, mimeType: 'image/png');
      await Share.shareXFiles([xFile], text: text);
    } catch (e) {
      debugPrint('Error sharing to WhatsApp: $e');
    }
  }

  /// Shares card to Instagram Stories with interactive deep link copied to clipboard
  Future<void> shareToInstagramStories({
    required File imageFile,
    required String contentUrl,
  }) async {
    // 1. Copy deep link to clipboard for the Story Link Sticker
    await copyLink(contentUrl);

    // 2. Try launching Instagram Stories URL scheme if available (iOS / Android)
    final instagramStoriesUri = Uri.parse('instagram-stories://share');
    if (await canLaunchUrl(instagramStoriesUri)) {
      try {
        await launchUrl(instagramStoriesUri, mode: LaunchMode.externalApplication);
        return;
      } catch (_) {
        // Fallback to system share
      }
    }

    // 3. Fallback to standard system share with image
    final xFile = XFile(imageFile.path, mimeType: 'image/png');
    await Share.shareXFiles(
      [xFile],
      text: 'ANVAY • અન્વય — $contentUrl',
    );
  }
}
