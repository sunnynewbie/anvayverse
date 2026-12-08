import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/reader_prefs.dart';

/// Keeps [KathaReaderPrefs] on the device.
class KathaReaderPrefsRepository {
  static const _key = 'katha_reader_prefs_v1';

  Future<KathaReaderPrefs> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return const KathaReaderPrefs();
    try {
      return KathaReaderPrefs.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const KathaReaderPrefs();
    }
  }

  Future<void> save(KathaReaderPrefs value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(value.toJson()));
  }
}
