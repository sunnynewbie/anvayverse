import 'package:bhaktivaani/core/localization/bloc/locale_bloc.dart';
import 'package:bhaktivaani/features/katha/data/datasources/katha_local_datasource.dart';
import 'package:bhaktivaani/features/katha/data/repositories/katha_repository_impl.dart';
import 'package:bhaktivaani/features/katha/domain/entities/content_block.dart';
import 'package:bhaktivaani/features/katha/domain/entities/segment.dart';
import 'package:bhaktivaani/features/katha/domain/entities/story.dart';
import 'package:bhaktivaani/features/katha/domain/entities/universe.dart';
import 'package:bhaktivaani/features/katha/domain/usecases/get_katha_feed_usecase.dart';
import 'package:bhaktivaani/features/katha/domain/usecases/get_katha_story_usecase.dart';
import 'package:bhaktivaani/features/katha/domain/usecases/get_katha_universe_usecase.dart';
import 'package:bhaktivaani/features/katha/domain/usecases/katha_bookmark_usecase.dart';
import 'package:bhaktivaani/features/katha/domain/usecases/katha_reading_position_usecase.dart';
import 'package:bhaktivaani/features/katha/presentation/bloc/bookmark/katha_bookmark_bloc.dart';
import 'package:bhaktivaani/features/katha/presentation/bloc/reader/katha_reader_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'katha_unit_test.dart' show FakeKathaRemoteDataSource;

/// The mockups' story.
const jackal = KathaStory(
  id: 'story-jackal',
  universeId: 'u-panchatantra',
  slug: 'the-blue-jackal',
  titleEn: 'The Blue Jackal',
  titleGu: 'વાદળી શિયાળ',
  titleHi: 'नीला सियार',
  introductionEn: '',
  introductionGu: '',
  introductionHi: '',
  retellingNoteEn: '',
  retellingNoteGu: '',
  retellingNoteHi: '',
  coverAssetUrl: '',
  displayOrder: 1,
);

const _titles = [
  {'en': 'The Dyer’s Vat', 'gu': 'રંગારાનો કુંડો', 'hi': 'रंगरेज़ का हौज़'},
  {'en': 'The Forest Throne', 'gu': 'જંગલનું સિંહાસન', 'hi': 'जंगल का सिंहासन'},
  {'en': 'The Twilight Howl', 'gu': 'સાંજની લાળી', 'hi': 'साँझ की पुकार'},
];

const _texts = {
  'en':
      'The animals had never seen a blue creature. Lions, tigers and deer bowed low, and the jackal ruled them all from a stone throne.',
  'gu':
      'જંગલનાં પ્રાણીઓએ ક્યારેય વાદળી પ્રાણી જોયું નહોતું. સિંહ, વાઘ અને હરણ સૌ નમી પડ્યાં, અને શિયાળ પથ્થરના સિંહાસન પરથી રાજ કરવા લાગ્યો.',
  'hi':
      'जंगल के जानवरों ने कभी नीला प्राणी नहीं देखा था। शेर, बाघ और हिरण सब झुक गए, और सियार पत्थर के सिंहासन से राज करने लगा।',
};

const _speakers = {'en': 'Chandarava', 'gu': 'ચંડરવ', 'hi': 'चंडरव'};

const _lines = {
  'en': 'Indra himself has sent me to be your king.',
  'gu': 'સ્વયં ઇન્દ્રએ મને તમારો રાજા બનાવીને મોકલ્યો છે.',
  'hi': 'स्वयं इंद्र ने मुझे तुम्हारा राजा बनाकर भेजा है।',
};

const morals = {
  'en': 'You can borrow a colour, but not a voice.',
  'gu': 'રંગ ઉધાર લઈ શકાય, અવાજ નહીં.',
  'hi': 'रंग उधार लिया जा सकता है, आवाज़ नहीं।',
};

final jackalScenes = scenes();

List<KathaSegment> scenes({bool narrated = false}) => [
  for (var i = 0; i < 3; i++)
    KathaSegment(
      id: 'seg-${i + 1}',
      storyId: jackal.id,
      canonicalSegmentKey: 'jackal.${i + 1}',
      displayOrder: i + 1,
      titleEn: _titles[i]['en'],
      titleGu: _titles[i]['gu'],
      titleHi: _titles[i]['hi'],
      narration: narrated
          ? {
              for (final language in _texts.keys)
                language: {'fullAudioUrl': '/audio/$language-${i + 1}.mp3'},
            }
          : const {},
      localizedBlocks: {
        for (final language in _texts.keys)
          language: [
            KathaContentBlock(
              id: 'p$i$language',
              type: ContentBlockType.paragraph,
              text: _texts[language],
            ),
            if (i == 1)
              KathaContentBlock(
                id: 'd$i$language',
                type: ContentBlockType.dialogue,
                speaker: _speakers[language],
                text: _lines[language],
              ),
            if (i == 2)
              KathaContentBlock(
                id: 'q$language',
                type: ContentBlockType.quote,
                text: morals[language],
              ),
          ],
      },
    ),
];

const crane = KathaStory(
  id: 'story-crane',
  universeId: 'u-panchatantra',
  slug: 'the-crane-and-the-crab',
  titleEn: 'The Crane and the Crab',
  titleGu: 'બગલો અને કરચલો',
  titleHi: 'बगुला और केकड़ा',
  introductionEn: '',
  introductionGu: '',
  introductionHi: '',
  retellingNoteEn: '',
  retellingNoteGu: '',
  retellingNoteHi: '',
  coverAssetUrl: '',
  displayOrder: 2,
  totalSegments: 3,
  readingMinutes: 5,
);

class FixtureRemote extends FakeKathaRemoteDataSource {
  FixtureRemote({this.story = jackal, List<KathaSegment>? scenes})
      : scenes = scenes ?? jackalScenes;

  final KathaStory story;
  final List<KathaSegment> scenes;

  @override
  Future<KathaStory> getStory(String idOrSlug, {String? lang}) async =>
      idOrSlug == crane.id ? crane : story;

  @override
  Future<KathaUniverse> getUniverse(String id) async => const KathaUniverse(
        id: 'u-panchatantra',
        slug: 'panchatantra',
        titleEn: 'Panchatantra',
        titleGu: 'પંચતંત્ર',
        titleHi: 'पंचतंत्र',
        shortDescriptionEn: '',
        shortDescriptionGu: '',
        shortDescriptionHi: '',
        coverAssetUrl: '',
        displayOrder: 1,
      );

  @override
  Future<List<KathaStory>> getStories({
    String? universeId,
    String? lang,
    String? status,
    int? page,
    int? limit,
  }) async =>
      (page ?? 1) > 1 ? [] : [story, crane];

  @override
  Future<List<KathaSegment>> getSegments(String storyId, {String? lang}) async =>
      scenes;
}

KathaRepositoryImpl fixtureRepository([FixtureRemote? remote]) => KathaRepositoryImpl(
      localDataSource: KathaLocalDataSourceImpl(),
      remoteDataSource: remote ?? FixtureRemote(),
    );

KathaReaderBloc readerBloc(KathaRepositoryImpl repository) => KathaReaderBloc(
      getKathaStoryUseCase: GetKathaStoryUseCase(repository),
      getKathaFeedUseCase: GetKathaFeedUseCase(repository),
      getKathaUniverseUseCase: GetKathaUniverseUseCase(repository),
      readingPositionUseCase: KathaReadingPositionUseCase(repository),
      bookmarkUseCase: KathaBookmarkUseCase(repository),
    );

/// The reader reads the app language as it opens, before any event could run.
class _FixedLocale extends LocaleBloc {
  _FixedLocale(String code) {
    // ignore: invalid_use_of_visible_for_testing_member
    emit(LocaleState(locale: Locale(code)));
  }
}

/// An app language that is set from the start.
LocaleBloc fixedLocale(String code) => _FixedLocale(code);

/// A reader screen with the router and blocs it expects above it.
Widget hostReader(
  Widget page, {
  required KathaReaderBloc bloc,
  String languageCode = 'en',
  KathaRepositoryImpl? repository,
}) {
  final router = GoRouter(
    routes: [GoRoute(path: '/', builder: (context, state) => page)],
  );
  return MultiBlocProvider(
    providers: [
      BlocProvider<LocaleBloc>(create: (_) => fixedLocale(languageCode)),
      BlocProvider.value(value: bloc),
      BlocProvider(
        create: (_) => KathaBookmarkBloc(
          bookmarkUseCase: KathaBookmarkUseCase(repository ?? fixtureRepository()),
        ),
      ),
    ],
    child: Router.withConfig(config: router),
  );
}

/// A tale that ends in a riddle, with or without answers to pick from.
KathaStory riddleStory({bool withOptions = true}) => KathaStory(
      id: jackal.id,
      universeId: 'u-vikram',
      slug: 'the-swapped-heads',
      titleEn: 'The Swapped Heads',
      titleGu: 'બદલાયેલાં માથાં',
      titleHi: 'बदले हुए सिर',
      introductionEn: '',
      introductionGu: '',
      introductionHi: '',
      retellingNoteEn: '',
      retellingNoteGu: '',
      retellingNoteHi: '',
      coverAssetUrl: '',
      displayOrder: 6,
      betaalRiddle: const {
        'en': 'In her grief she joined their heads back, but swapped them. '
            'Tell me, king: which one is now her husband?',
        'gu': 'શોકમાં તેણે બંનેનાં માથાં જોડ્યાં, પણ અદલાબદલી થઈ ગઈ. '
            'કહો રાજા: હવે તેનો પતિ કોણ?',
        'hi': 'शोक में उसने दोनों के सिर जोड़े, पर अदला-बदली हो गई। '
            'बताओ राजा: अब उसका पति कौन है?',
      },
      vikramVerdict: const {
        'en': 'The one with the husband’s head. The head rules the body.',
        'gu': 'જેના પર પતિનું માથું છે તે. માથું શરીરનું રાજા છે.',
        'hi': 'जिस पर पति का सिर है। सिर शरीर का राजा है।',
      },
      betaalOptions: withOptions
          ? const {
              'en': [
                'The one with her husband’s body',
                'The one with her husband’s head',
                'Neither of them any more',
              ],
              'gu': ['પતિના ધડવાળો', 'પતિના માથાવાળો', 'બેમાંથી કોઈ નહીં'],
              'hi': ['पति के धड़ वाला', 'पति के सिर वाला', 'दोनों में से कोई नहीं'],
              'answerIndex': 1,
            }
          : null,
    );
