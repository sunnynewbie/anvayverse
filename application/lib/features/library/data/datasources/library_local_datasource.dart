import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart' show rootBundle;
import '../models/work_model.dart';

abstract class LibraryLocalDataSource {
  Future<List<WorkModel>> getWorks();
  Future<List<String>> getSearchSuggestions({String? language});
}

class LibraryLocalDataSourceImpl implements LibraryLocalDataSource {
  List<WorkModel>? _cachedWorks;

  static const List<String> _kPackIds = [
    'D01', 'D02', 'D03', 'D04', 'D05', 'D06', 'D07', 'D08',
    'D09', 'D11', 'D12', 'D13', 'D17', 'D18', 'D19', 'D20',
  ];

  @override
  Future<List<String>> getSearchSuggestions({String? language}) async {
    final langKey = language ?? 'en';
    final suggestions = <String>{};

    // 1. Try reading forms taxonomy
    try {
      final file = File('data/taxonomy/forms.json');
      List<dynamic>? formsList;
      if (await file.exists()) {
        final content = await file.readAsString();
        formsList = jsonDecode(content) as List<dynamic>?;
      } else {
        final content = await rootBundle.loadString('data/taxonomy/forms.json');
        formsList = jsonDecode(content) as List<dynamic>?;
      }
      if (formsList != null) {
        for (final item in formsList) {
          if (item is Map<String, dynamic>) {
            final val = item[langKey] ?? item['gujlish'] ?? item['en'] ?? item['gu'];
            if (val is String && val.trim().isNotEmpty) {
              suggestions.add(val.trim());
            }
          }
        }
      }
    } catch (_) {}

    // 2. Add top works titles
    try {
      final works = await getWorks();
      for (final w in works.take(5)) {
        final title = w.title.forLocale(langKey);
        if (title.isNotEmpty) {
          suggestions.add(title);
        }
      }
    } catch (_) {}

    return suggestions.take(8).toList();
  }

  @override
  Future<List<WorkModel>> getWorks() async {
    if (_cachedWorks != null && _cachedWorks!.isNotEmpty) {
      return _cachedWorks!;
    }

    final loadedWorks = <WorkModel>[];

    for (final packId in _kPackIds) {
      final packPath = 'data/exports/packs/$packId.json';

      // 1. Try direct file system access (instant in local / desktop / tests)
      try {
        final file = File(packPath);
        if (await file.exists()) {
          final content = await file.readAsString();
          final map = jsonDecode(content) as Map<String, dynamic>;
          final worksList = map['works'] as List<dynamic>? ?? [];
          for (final item in worksList) {
            if (item is Map<String, dynamic>) {
              loadedWorks.add(WorkModel.fromJson(item));
            }
          }
          continue;
        }
      } catch (_) {}

      // 2. Fallback to asset rootBundle in packaged builds
      try {
        final content = await rootBundle.loadString(packPath);
        final map = jsonDecode(content) as Map<String, dynamic>;
        final worksList = map['works'] as List<dynamic>? ?? [];
        for (final item in worksList) {
          if (item is Map<String, dynamic>) {
            loadedWorks.add(WorkModel.fromJson(item));
          }
        }
      } catch (_) {
        try {
          final content = await rootBundle.loadString('assets/$packPath');
          final map = jsonDecode(content) as Map<String, dynamic>;
          final worksList = map['works'] as List<dynamic>? ?? [];
          for (final item in worksList) {
            if (item is Map<String, dynamic>) {
              loadedWorks.add(WorkModel.fromJson(item));
            }
          }
        } catch (_) {}
      }
    }

    if (loadedWorks.isNotEmpty) {
      _cachedWorks = loadedWorks;
      return _cachedWorks!;
    }

    return _cachedWorks ?? <WorkModel>[];
  }
}
