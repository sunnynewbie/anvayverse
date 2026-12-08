import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:bhaktivaani/core/error/failures.dart';
import 'package:bhaktivaani/core/localization/app_locale.dart';
import 'package:bhaktivaani/core/localization/app_localizations.dart';
import 'package:bhaktivaani/core/localization/fallback_localizations_delegate.dart';
import 'package:bhaktivaani/core/network/api_service.dart';
import 'package:bhaktivaani/core/utils/result.dart';
import 'package:bhaktivaani/features/deities/data/models/deity_model.dart';
import 'package:bhaktivaani/features/deities/domain/entities/deity_entity.dart';
import 'package:bhaktivaani/features/deities/domain/repositories/deity_repository.dart';
import 'package:bhaktivaani/features/library/data/models/label_model.dart';
import 'package:bhaktivaani/features/library/data/models/work_model.dart';
import 'package:bhaktivaani/features/library/data/models/work_stanza_model.dart';
import 'package:bhaktivaani/features/library/domain/entities/work_entity.dart';
import 'package:bhaktivaani/features/library/domain/repositories/library_repository.dart';

/// Wraps test widgets in a full MaterialApp with all localization delegates.
Widget createLocalizedTestWidget({
  required Widget child,
  Locale locale = const Locale('en'),
}) {
  return MaterialApp(
    locale: locale,
    supportedLocales: AppLocale.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      FallbackMaterialLocalizationsDelegate(),
      FallbackCupertinoLocalizationsDelegate(),
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: Scaffold(body: child),
  );
}

/// Multilingual Mock Data for Testing
final mockTitle = LabelModel(
  gu: 'શિવ તાંડવ સ્તોત્રમ',
  gujlish: 'Shiv Tandav Stotram',
  hi: 'शिव तांडव स्तोत्रम',
  sa: 'शिवताण्डवस्तोत्रम्',
  mr: 'शिव तांडव स्तोत्र',
  bn: 'শিব তাণ্ডব স্তোত্রম',
  ta: 'சிவ தாண்டவ ஸ்தோத்திரம்',
  te: 'శివ తాండవ స్తోత్రం',
  en: 'Shiv Tandav Stotram',
);

final mockDeityLabel = LabelModel(
  gu: 'શિવ',
  gujlish: 'Shiv',
  hi: 'शिव',
  sa: 'शिवः',
  mr: 'शिव',
  bn: 'শিব',
  ta: 'சிவன்',
  te: 'శివుడు',
  en: 'Lord Shiva',
);

final mockFormLabel = LabelModel(
  gu: 'સ્તોત્ર',
  gujlish: 'Stotra',
  hi: 'स्तोत्र',
  sa: 'स्तोत्रम्',
  mr: 'स्तोत्र',
  bn: 'স্তোত্র',
  ta: 'ஸ்தோத்திரம்',
  te: 'స్తోత్రం',
  en: 'Hymn / Stotra',
);

final mockWorkModel = WorkModel(
  slug: 'shiv-tandav-stotram',
  title: mockTitle,
  deityId: 'shiv',
  deity: mockDeityLabel,
  formId: 'stotra',
  form: mockFormLabel,
  occasionIds: const ['daily', 'shivratri'],
  authorName: 'Ravan',
  durationMin: 7,
  status: 'published',
  version: 1,
  stanzas: const [
    WorkStanzaModel(
      order: 1,
      label: LabelModel(gu: 'શ્લોક ૧', gujlish: 'Shloka 1', en: 'Verse 1'),
      text: 'જટાટવીગલજ્જલપ્રવાહપાવિતસ્થલે...',
      iast: 'Jatatavigalajjala pravahapavitasthale...',
      meaning: 'With his neck consecrated by the flow of water that flows from his hair...',
    ),
  ],
);

final mockDeityModel = DeityModel(
  id: 'shiv',
  gu: 'શિવ',
  gujlish: 'Shiv',
  hi: 'शिव',
  sa: 'शिवः',
  mr: 'शिव',
  bn: 'শিব',
  ta: 'சிவன்',
  te: 'శివుడు',
  en: 'Lord Shiva',
  count: 12,
  icon: '🔱',
  family: 'shaiva',
  isNew: true,
);

final mockDeityVishnu = DeityModel(
  id: 'vishnu',
  gu: 'વિષ્ણુ',
  gujlish: 'Vishnu',
  hi: 'विष्णु',
  sa: 'विष्णुः',
  mr: 'विष्णू',
  bn: 'বিষ্ণু',
  ta: 'விஷ்ணு',
  te: 'విష్ణువు',
  en: 'Lord Vishnu',
  count: 8,
  icon: '🪷',
  family: 'vaishnava',
  isNew: false,
);

/// Fake API Service for pure unit tests without live HTTP sockets
class FakeApiService implements ApiService {
  Map<String, dynamic>? mockWorksResponse;
  Map<String, dynamic>? mockWorkBySlugResponse;
  List<dynamic>? mockDeitiesResponse;
  Map<String, dynamic>? mockDeityByIdResponse;
  bool shouldThrow = false;

  @override
  Future<Map<String, dynamic>> getWorks({
    String? deityId,
    String? formId,
    String? language,
    String? script,
    List<String>? occasionIds,
    String? search,
    int page = 1,
    int limit = 50,
  }) async {
    if (shouldThrow) throw Exception('API Network Error');
    return mockWorksResponse ??
        {
          'works': [
            {
              'slug': 'shiv-tandav-stotram',
              'title': {
                'gu': 'શિવ તાંડવ સ્તોત્રમ',
                'gujlish': 'Shiv Tandav Stotram',
                'en': 'Shiv Tandav Stotram',
                'hi': 'शिव तांडव स्तोत्रम',
              },
              'deityId': deityId ?? 'shiv',
              'deity': {'gu': 'શિવ', 'gujlish': 'Shiv', 'en': 'Lord Shiva'},
              'formId': formId ?? 'stotra',
              'form': {'gu': 'સ્તોત્ર', 'gujlish': 'Stotra', 'en': 'Stotra'},
              'occasionIds': ['daily'],
              'authorName': 'Ravan',
              'language': language ?? 'gu',
              'script': script ?? 'gu',
              'durationMin': 7,
              'status': 'published',
              'version': 1,
              'stanzas': [],
            }
          ]
        };
  }

  @override
  Future<Map<String, dynamic>> getWorkBySlug(String slug) async {
    if (shouldThrow) throw Exception('Work not found on API');
    return mockWorkBySlugResponse ??
        {
          'slug': slug,
          'title': {'gu': 'શિવ તાંડવ સ્તોત્રમ', 'gujlish': 'Shiv Tandav', 'en': 'Shiv Tandav'},
          'deityId': 'shiv',
          'deity': {'gu': 'શિવ', 'gujlish': 'Shiv'},
          'formId': 'stotra',
          'form': {'gu': 'સ્તોત્ર', 'gujlish': 'Stotra'},
          'occasionIds': ['daily'],
          'status': 'published',
          'stanzas': [],
        };
  }

  @override
  Future<List<dynamic>> getDeities({String? parentId}) async {
    if (shouldThrow) throw Exception('Deities API Error');
    return mockDeitiesResponse ??
        [
          {
            'id': 'shiv',
            'gu': 'શિવ',
            'gujlish': 'Shiv',
            'hi': 'शिव',
            'en': 'Lord Shiva',
            'count': 12,
            'icon': '🔱',
            'family': 'shaiva',
            'isNew': true,
          },
          {
            'id': 'vishnu',
            'gu': 'વિષ્ણુ',
            'gujlish': 'Vishnu',
            'hi': 'विष्णु',
            'en': 'Lord Vishnu',
            'count': 8,
            'icon': '🪷',
            'family': 'vaishnava',
            'isNew': false,
          }
        ];
  }

  @override
  Future<Map<String, dynamic>> getDeityById(String id) async {
    if (shouldThrow) throw Exception('Deity Not Found');
    return mockDeityByIdResponse ??
        {
          'id': id,
          'gu': 'શિવ',
          'gujlish': 'Shiv',
          'en': 'Lord Shiva',
          'count': 12,
          'icon': '🔱',
          'family': 'shaiva',
        };
  }

  @override
  Future<Map<String, dynamic>> getHealth() async => {'status': 'healthy'};

  @override
  Future<List<dynamic>> getForms() async => [
        {'id': 'aarti', 'gu': 'આરતી', 'en': 'Aarti', 'hi': 'आरती'},
        {'id': 'stotra', 'gu': 'સ્તોત્ર', 'en': 'Stotra', 'hi': 'स्तोत्र'},
        {'id': 'chalisa', 'gu': 'ચાલીસા', 'en': 'Chalisa', 'hi': 'चालीसा'},
      ];

  @override
  Future<Map<String, dynamic>> getFormById(String id) async => {};

  @override
  Future<List<dynamic>> getOccasions({String? group}) async => [];

  @override
  Future<Map<String, dynamic>> getOccasionById(String id) async => {};

  @override
  Future<Map<String, dynamic>> getRightsRegister(String slug) async => {};

  @override
  Future<List<dynamic>> getContentVersions() async => [];

  @override
  Future<Map<String, dynamic>> getLatestContentVersion() async => {};

  @override
  Future<List<dynamic>> getMediaAssets({
    String? category,
    String? categoryId,
    String? screenContext,
  }) async => [];

  @override
  Future<Map<String, dynamic>> getMediaAssetById(String id) async => {};

  @override
  Future<Map<String, dynamic>> getDeityRawSources(String id, {int page = 1, int limit = 20}) async => {};

  @override
  Future<Map<String, dynamic>> getFormRawSources(String id, {int page = 1, int limit = 20}) async => {};

  @override
  Future<List<dynamic>> getLanguages() async => [];

  @override
  Future<Map<String, dynamic>> getLanguageTranslations(String code) async => {};
}

/// Fake Repositories
class FakeLibraryRepository implements LibraryRepository {
  List<WorkEntity> works = [mockWorkModel];
  bool shouldFail = false;
  String? lastLanguageReceived;

  @override
  Future<Result<List<WorkEntity>>> getAllWorks({String? language}) async {
    lastLanguageReceived = language;
    if (shouldFail) return const Error(NotFoundFailure('Custom Failure'));
    return Success(works);
  }

  @override
  Future<Result<List<WorkEntity>>> getWorksByForm(String formId, {String? language}) async {
    lastLanguageReceived = language;
    if (shouldFail) return const Error(NotFoundFailure('Custom Failure'));
    return Success(works.where((w) => w.formId == formId).toList());
  }

  @override
  Future<Result<List<WorkEntity>>> getWorksByDeity(String deityId, {String? language}) async {
    lastLanguageReceived = language;
    if (shouldFail) return const Error(NotFoundFailure('Custom Failure'));
    return Success(works.where((w) => w.deityId == deityId).toList());
  }

  @override
  Future<Result<WorkEntity>> getWorkBySlug(String slug) async {
    if (shouldFail) return const Error(WorkNotFoundFailure());
    final match = works.where((w) => w.slug == slug).firstOrNull;
    if (match != null) return Success(match);
    return const Error(WorkNotFoundFailure());
  }

  @override
  Future<Result<List<WorkEntity>>> searchWorks(String query) async {
    if (shouldFail) return const Error(NotFoundFailure('Search failed'));
    return Success(works);
  }

  @override
  Future<Result<List<String>>> getSearchSuggestions({String? language}) async {
    if (shouldFail) return const Error(NotFoundFailure('Suggestions failed'));
    if (language == 'hi') return const Success(['आरती', 'स्तोत्र', 'चालीसा']);
    if (language == 'gu') return const Success(['આરતી', 'સ્તોત્ર', 'ચાલીસા']);
    return const Success(['Aarti', 'Stotra', 'Chalisa']);
  }
}

class FakeDeityRepository implements DeityRepository {
  List<DeityEntity> deities = [mockDeityModel, mockDeityVishnu];
  bool shouldFail = false;

  @override
  Future<Result<List<DeityEntity>>> getAllDeities() async {
    if (shouldFail) return const Error(NotFoundFailure('Deity fetch failed'));
    return Success(deities);
  }

  @override
  Future<Result<List<DeityEntity>>> getDeitiesByFamily(String family) async {
    if (shouldFail) return const Error(NotFoundFailure('Deity fetch failed'));
    return Success(deities.where((d) => d.family == family).toList());
  }

  @override
  Future<Result<DeityEntity>> getDeityById(String deityId) async {
    if (shouldFail) return const Error(DeityNotFoundFailure());
    final match = deities.where((d) => d.id == deityId).firstOrNull;
    if (match != null) return Success(match);
    return const Error(DeityNotFoundFailure());
  }
}
