import 'package:flutter_test/flutter_test.dart';
import 'package:bhaktivaani/core/error/failures.dart';

void main() {
  group('Failures Multilingual Localization Tests', () {
    test('ServerFailure provides localized messages across languages', () {
      const failure = ServerFailure();
      expect(failure.message, 'Server connection error');
      expect(failure.localizedMessage('en'), 'Server connection error');
      expect(failure.localizedMessage('gu'), 'સર્વર જોડાણમાં ક્ષતિ આવી છે');
      expect(failure.localizedMessage('hi'), 'सर्वर कनेक्शन त्रुटि');
      expect(failure.localizedMessage('sa'), 'सर्वर संयोजन दोषः');
      expect(failure.localizedMessage('mr'), 'सर्व्हर कनेक्शन त्रुटी');
      expect(failure.localizedMessage('bn'), 'সার্ভার সংযোগে ত্রুটি');
      expect(failure.localizedMessage('ta'), 'சர்வர் இணைப்பு பிழை');
      expect(failure.localizedMessage('te'), 'సర్వర్ కనెక్షన్ లోపం');
    });

    test('CacheFailure provides localized messages across languages', () {
      const failure = CacheFailure();
      expect(failure.localizedMessage('en'), 'Offline cache unavailable');
      expect(failure.localizedMessage('gu'), 'ઑફલાઇન ડેટા ઉપલબ્ધ નથી');
      expect(failure.localizedMessage('hi'), 'ऑफ़लाइन डेटा उपलब्ध नहीं है');
      expect(failure.localizedMessage('ta'), 'ஆஃப்லைன் தரவு கிடைக்கவில்லை');
    });

    test('WorkNotFoundFailure provides localized messages', () {
      const failure = WorkNotFoundFailure();
      expect(failure.localizedMessage('en'), 'Work not found');
      expect(failure.localizedMessage('gu'), 'રચના મળી નથી');
      expect(failure.localizedMessage('hi'), 'रचना नहीं मिली');
      expect(failure.localizedMessage('sa'), 'रचना न प्राप्ता');
      expect(failure.localizedMessage('mr'), 'रचना सापडली नाही');
      expect(failure.localizedMessage('bn'), 'রচনা পাওয়া যায়নি');
      expect(failure.localizedMessage('ta'), 'படைப்பு கிடைக்கவில்லை');
      expect(failure.localizedMessage('te'), 'రచన కనుగొనబడలేదు');
    });

    test('DeityNotFoundFailure provides localized messages', () {
      const failure = DeityNotFoundFailure();
      expect(failure.localizedMessage('en'), 'Deity not found');
      expect(failure.localizedMessage('gu'), 'ઇષ્ટદેવ મળ્યા નથી');
      expect(failure.localizedMessage('hi'), 'इष्टदेव नहीं मिले');
      expect(failure.localizedMessage('ta'), 'இஷ்டதெய்வம் கிடைக்கவில்லை');
      expect(failure.localizedMessage('te'), 'ఇష్టదైవం కనుగొనబడలేదు');
    });
  });
}

