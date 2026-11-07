import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart' show rootBundle;
import '../models/deity_model.dart';

abstract class DeityLocalDataSource {
  Future<List<DeityModel>> getDeities();
}

class DeityLocalDataSourceImpl implements DeityLocalDataSource {
  List<DeityModel>? _cachedDeities;

  @override
  Future<List<DeityModel>> getDeities() async {
    if (_cachedDeities != null && _cachedDeities!.isNotEmpty) {
      return _cachedDeities!;
    }

    // Try direct file access first (instant in local / test / offline runtime)
    try {
      final file = File('data/taxonomy/deities.json');
      if (await file.exists()) {
        final content = await file.readAsString();
        final list = jsonDecode(content) as List<dynamic>;
        _cachedDeities = list
            .whereType<Map<String, dynamic>>()
            .map(DeityModel.fromJson)
            .toList();
        return _cachedDeities!;
      }
    } catch (_) {}

    // Fallback to Flutter asset rootBundle in packaged builds
    try {
      final jsonString =
          await rootBundle.loadString('data/taxonomy/deities.json');
      final list = jsonDecode(jsonString) as List<dynamic>;
      _cachedDeities = list
          .whereType<Map<String, dynamic>>()
          .map(DeityModel.fromJson)
          .toList();
      return _cachedDeities!;
    } catch (_) {
      try {
        final jsonString =
            await rootBundle.loadString('assets/data/taxonomy/deities.json');
        final list = jsonDecode(jsonString) as List<dynamic>;
        _cachedDeities = list
            .whereType<Map<String, dynamic>>()
            .map(DeityModel.fromJson)
            .toList();
        return _cachedDeities!;
      } catch (_) {
        return _cachedDeities ?? <DeityModel>[];
      }
    }
  }
}
