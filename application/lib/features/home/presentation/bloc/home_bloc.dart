import 'package:bhaktivaani/core/localization/app_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../deities/domain/entities/deity_entity.dart';
import '../../../deities/domain/usecases/get_deities_usecase.dart';
import '../../../library/domain/entities/work_entity.dart';
import '../../../library/domain/usecases/get_works_usecase.dart';
import 'home_event.dart';
import 'home_state.dart';

export 'home_event.dart';
export 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final GetWorksUseCase getWorksUseCase;
  final GetDeitiesUseCase getDeitiesUseCase;

  HomeBloc({
    required this.getWorksUseCase,
    required this.getDeitiesUseCase,
  }) : super(const HomeInitial()) {
    on<LoadHomeFeedEvent>((event, emit) async {
      emit(const HomeLoading());

      // Parallelize remote fetches for optimal initial feed load time
      final results = await Future.wait([
        getWorksUseCase(language: event.languageCode),
        getDeitiesUseCase(),
      ]);
      final worksRes = results[0] as dynamic;
      final deitiesRes = results[1] as dynamic;

      final lang = event.languageCode ?? 'en';

      if (worksRes.isFailure) {
        emit(HomeError(
          worksRes.failureOrNull?.localizedMessage(lang) ??
              AppLocalizations.getLocalizedString('loadError', lang),
        ));
        return;
      }

      final allWorks = List<WorkEntity>.from(worksRes.dataOrNull ?? []);
      final allDeities = List<DeityEntity>.from(deitiesRes.dataOrNull ?? []);

      if (allWorks.isEmpty) {
        emit(HomeError(AppLocalizations.getLocalizedString('noWorks', lang)));
        return;
      }

      final now = DateTime.now();
      final dayName = _getDayName(now.weekday, lang);
      final prefix = _getAuspiciousPrefix(lang);
      final timeGreeting = _getTimeGreeting(now.hour, lang);
      final featured = _findFeaturedWorkForDay(now.weekday, allWorks);

      final categoryCounts = <String, int>{};
      for (final work in allWorks) {
        final form = work.formId;
        categoryCounts[form] = (categoryCounts[form] ?? 0) + 1;
      }

      emit(HomeLoaded(
        featuredWork: featured,
        deities: allDeities.take(8).toList(),
        popularWorks: allWorks.take(6).toList(),
        currentAuspiciousDate: '$prefix $dayName',
        timeGreeting: timeGreeting,
        featuredDayBadge: '$prefix $dayName',
        totalDeitiesCount: allDeities.length,
        totalWorksCount: allWorks.length,
        categoryCounts: categoryCounts,
      ));
    });
  }

  static String _getDayName(int weekday, String lang) {
    switch (lang) {
      case 'hi':
      case 'sa':
        const days = ['सोमवार', 'मंगलवार', 'बुधवार', 'गुरुवार', 'शुक्रवार', 'शनिवार', 'रविवार'];
        return days[weekday - 1];
      case 'mr':
        const days = ['सोमवार', 'मंगळवार', 'बुधवार', 'गुरुवार', 'शुक्रवार', 'शनिवार', 'रविवार'];
        return days[weekday - 1];
      case 'bn':
        const days = ['সোমবার', 'মঙ্গলবার', 'বুধবার', 'বৃহস্পতিবার', 'শুক্রবার', 'শনিবার', 'রবিবার'];
        return days[weekday - 1];
      case 'ta':
        const days = ['திங்கள்', 'செவ்வாய்', 'புதன்', 'வியாழன்', 'வெள்ளி', 'சனி', 'ஞாயிறு'];
        return days[weekday - 1];
      case 'te':
        const days = ['సోమవారం', 'మంగళవారం', 'బుధవారం', 'గురువారం', 'శుక్రవారం', 'శనివారం', 'ఆదివారం'];
        return days[weekday - 1];
      case 'en':
        const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
        return days[weekday - 1];
      case 'gu':
      default:
        const days = ['સોમવાર', 'મંગળવાર', 'બુધવાર', 'ગુરુવાર', 'શુક્રવાર', 'શનિવાર', 'રવિવાર'];
        return days[weekday - 1];
    }
  }

  static String _getAuspiciousPrefix(String lang) {
    switch (lang) {
      case 'hi':
      case 'sa':
      case 'mr':
        return 'शुभ';
      case 'bn':
        return 'শুভ';
      case 'ta':
        return 'சுப';
      case 'te':
        return 'శుభ';
      case 'en':
        return 'Auspicious';
      case 'gu':
      default:
        return 'શુભ';
    }
  }

  static String _getTimeGreeting(int hour, String lang) {
    switch (lang) {
      case 'gu':
        if (hour >= 4 && hour < 11) return 'પ્રભાત કાળ • દૈનિક સાધના';
        if (hour >= 11 && hour < 16) return 'મધ્યાહન કાળ • સ્મરણ';
        if (hour >= 16 && hour < 20) return 'સંધ્યા કાળ • દૈનિક આરતી';
        return 'રાત્રિ કાળ • શાંત ધ્યાન';
      case 'hi':
        if (hour >= 4 && hour < 11) return 'प्रातः काल • दैनिक साधना';
        if (hour >= 11 && hour < 16) return 'मध्याह्न काल • स्मरण';
        if (hour >= 16 && hour < 20) return 'संध्या काल • दैनिक आरती';
        return 'रात्रि काल • शांत ध्यान';
      case 'sa':
        if (hour >= 4 && hour < 11) return 'प्रातः कालः • दैनिक साधना';
        if (hour >= 11 && hour < 16) return 'मध्याह्न कालः • स्मरणम्';
        if (hour >= 16 && hour < 20) return 'सायं कालः • दैनिक आरती';
        return 'रात्रि कालः • शान्त ध्यानम्';
      case 'mr':
        if (hour >= 4 && hour < 11) return 'सकाळची वेळ • दैनिक साधना';
        if (hour >= 11 && hour < 16) return 'मध्यान्ह काळ • स्मरण';
        if (hour >= 16 && hour < 20) return 'संध्याकाळ • दैनिक आरती';
        return 'रात्रौ • शांत ध्यान';
      case 'bn':
        if (hour >= 4 && hour < 11) return 'প্রভাত কাল • দৈনিক সাধনা';
        if (hour >= 11 && hour < 16) return 'মধ্যাহ্ন কাল • স্মরণ';
        if (hour >= 16 && hour < 20) return 'সন্ধ্যা কাল • দৈনিক আরতি';
        return 'রাত্রি কাল • শান্ত ধ্যান';
      case 'ta':
        if (hour >= 4 && hour < 11) return 'காலை நேரம் • தினசரி சாதனை';
        if (hour >= 11 && hour < 16) return 'நண்பகல் நேரம் • நினைவு';
        if (hour >= 16 && hour < 20) return 'மாலை நேரம் • தினசரி ஆரத்தி';
        return 'இரவு நேரம் • அமைதியான தியானம்';
      case 'te':
        if (hour >= 4 && hour < 11) return 'ఉదయ కాలం • దైనిక సాధన';
        if (hour >= 11 && hour < 16) return 'మధ్యాహ్న కాలం • స్మరణ';
        if (hour >= 16 && hour < 20) return 'సాయంత్ర కాలం • దైనిక ఆరతి';
        return 'రాత్రి కాలం • ప్రశాంత ధ్యానం';
      case 'en':
      default:
        if (hour >= 4 && hour < 11) return 'Morning • Daily Sadhana';
        if (hour >= 11 && hour < 16) return 'Midday • Remembrance';
        if (hour >= 16 && hour < 20) return 'Evening • Daily Aarti';
        return 'Night • Peaceful Chanting';
    }
  }

  static WorkEntity _findFeaturedWorkForDay(int weekday, List<WorkEntity> works) {
    String preferredDeityId;
    String preferredDeitySlug;
    String preferredSlug;

    switch (weekday) {
      case DateTime.monday:
        preferredDeityId = 'D02';
        preferredDeitySlug = 'shiv';
        preferredSlug = 'shiv-tandav-stotram';
        break;
      case DateTime.tuesday:
        preferredDeityId = 'D06';
        preferredDeitySlug = 'hanuman';
        preferredSlug = 'hanuman-chalisa';
        break;
      case DateTime.wednesday:
        preferredDeityId = 'D01';
        preferredDeitySlug = 'ganesh';
        preferredSlug = 'sankata-nashanam-ganesha-stotram';
        break;
      case DateTime.thursday:
        preferredDeityId = 'D03';
        preferredDeitySlug = 'vishnu';
        preferredSlug = 'vishnu-sahasranama';
        break;
      case DateTime.friday:
        preferredDeityId = 'D07';
        preferredDeitySlug = 'durga';
        preferredSlug = 'mahalakshmi-ashtakam';
        break;
      case DateTime.saturday:
        preferredDeityId = 'D06';
        preferredDeitySlug = 'hanuman';
        preferredSlug = 'sankat-mochan-hanumanashtak';
        break;
      case DateTime.sunday:
      default:
        preferredDeityId = 'D11';
        preferredDeitySlug = 'surya';
        preferredSlug = 'aditya-hridaya-stotram';
        break;
    }

    final bySlug = works.where((w) => w.slug == preferredSlug).firstOrNull;
    if (bySlug != null) return bySlug;

    final byDeity = works.where((w) =>
        w.deityId == preferredDeityId ||
        w.deityId == preferredDeitySlug ||
        w.deity.gujlish.toLowerCase().contains(preferredDeitySlug)).firstOrNull;
    if (byDeity != null) return byDeity;

    return works.first;
  }
}
