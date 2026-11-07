/// Production-grade Indic Unicode script transliterator for Bhakti Vani.
///
/// Translates Brahmi-derived Gujarati Unicode code points (U+0A81..U+0AF9)
/// into parallel Devanagari (Hindi, Sanskrit, Marathi), Bengali, Telugu, and Tamil.
abstract final class IndicTransliterator {
  static const int _gujaratiBase = 0x0A80;
  static const int _devanagariBase = 0x0900;
  static const int _bengaliBase = 0x0980;
  static const int _tamilBase = 0x0B80;
  static const int _teluguBase = 0x0C00;

  /// Transliterates Gujarati text into the script matching [languageCode].
  /// Supported: 'gu', 'hi', 'sa', 'mr', 'bn', 'te', 'ta', 'en'.
  static String transliterate(String text, String languageCode) {
    if (text.isEmpty) return text;

    switch (languageCode.toLowerCase()) {
      case 'gu':
        return text;
      case 'hi':
      case 'sa':
      case 'mr':
        return _convert(text, _devanagariBase);
      case 'bn':
        return _convert(text, _bengaliBase);
      case 'te':
        return _convert(text, _teluguBase);
      case 'ta':
        return _convertToTamil(text);
      case 'en':
      default:
        return text;
    }
  }

  static String _convert(String text, int targetBase) {
    final buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      final code = text.codeUnitAt(i);
      // Gujarati Unicode block: U+0A81 to U+0AF0
      if (code >= 0x0A81 && code <= 0x0AF0) {
        final rel = code - _gujaratiBase;
        buffer.writeCharCode(targetBase + rel);
      } else {
        buffer.writeCharCode(code);
      }
    }
    return buffer.toString();
  }

  static String _convertToTamil(String text) {
    final buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      final code = text.codeUnitAt(i);
      if (code >= 0x0A81 && code <= 0x0AF0) {
        final rel = code - _gujaratiBase;
        final targetCode = _tamilBase + rel;
        if (_isValidTamilCode(targetCode)) {
          buffer.writeCharCode(targetCode);
        } else {
          // Fallback to Devanagari glyph if Tamil lacks the specific aspirated glyph
          buffer.writeCharCode(_devanagariBase + rel);
        }
      } else {
        buffer.writeCharCode(code);
      }
    }
    return buffer.toString();
  }

  static bool _isValidTamilCode(int code) {
    return (code >= 0x0B82 && code <= 0x0B83) ||
        (code >= 0x0B85 && code <= 0x0B8A) ||
        (code >= 0x0B8E && code <= 0x0B90) ||
        (code >= 0x0B92 && code <= 0x0B95) ||
        (code >= 0x0B99 && code <= 0x0B9A) ||
        code == 0x0B9C ||
        code == 0x0B9E ||
        code == 0x0B9F ||
        (code >= 0x0BA3 && code <= 0x0BA4) ||
        (code >= 0x0BA8 && code <= 0x0BAA) ||
        (code >= 0x0BAE && code <= 0x0BB9) ||
        (code >= 0x0BBE && code <= 0x0BC2) ||
        (code >= 0x0BC6 && code <= 0x0BC8) ||
        (code >= 0x0BCA && code <= 0x0BCD) ||
        code == 0x0BD0 ||
        code == 0x0BD7;
  }
}
