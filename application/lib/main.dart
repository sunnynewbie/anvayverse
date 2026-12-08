import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'core/analytics/app_analytics_service.dart';
import 'core/constants/app_colors.dart';
import 'core/constants/app_strings.dart';
import 'core/constants/app_typography.dart';
import 'core/widgets/custom_error_widget.dart';
import 'core/di/injection.dart';
import 'core/localization/app_locale.dart';
import 'core/notifications/story_reminder.dart';
import 'core/localization/app_localizations.dart';
import 'core/localization/fallback_localizations_delegate.dart';
import 'core/localization/bloc/locale_bloc.dart';
import 'core/router/app_router.dart';
import 'features/katha/domain/repositories/katha_repository.dart';
import 'features/navigation/presentation/bloc/navigation_bloc.dart';
import 'features/katha/presentation/bloc/home/katha_home_bloc.dart';
import 'features/katha/presentation/bloc/home/katha_home_event.dart';
import 'features/katha/presentation/bloc/universe/katha_universe_bloc.dart';
import 'features/katha/presentation/bloc/reader/katha_reader_bloc.dart';
import 'features/katha/presentation/bloc/bookmark/katha_bookmark_bloc.dart';
import 'features/katha/presentation/bloc/report/katha_report_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Set a global error widget for uncaught Flutter errors
  ErrorWidget.builder = (FlutterErrorDetails details) => CustomErrorWidget(details);
  await initServiceLocator();
  // Anonymous privacy-first session & first-run telemetry
  sl<AppAnalyticsService>().initSessionAndCheckFirstInstall();
  // Send problem reports written while offline, now and on each return.
  sl<KathaRepository>().flushPendingReports();
  // Reschedule the reminder on launch and return, in case the clock changed.
  Future<void> refreshReminder() async =>
      StoryReminder().refresh(await LocaleBloc.savedLocale());
  refreshReminder();
  AppLifecycleListener(onResume: () {
    sl<KathaRepository>().flushPendingReports();
    refreshReminder();
  });
  runApp(const AnvayApp());

}

class AnvayApp extends StatelessWidget {
  const AnvayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<NavigationBloc>(
          create: (_) => sl<NavigationBloc>(),
        ),
        BlocProvider<LocaleBloc>(
          create: (_) => sl<LocaleBloc>(),
        ),
        BlocProvider<KathaHomeBloc>(
          create: (_) => sl<KathaHomeBloc>(),
        ),
        BlocProvider<KathaUniverseBloc>(
          create: (_) => sl<KathaUniverseBloc>(),
        ),
        BlocProvider<KathaReaderBloc>(
          create: (_) => sl<KathaReaderBloc>(),
        ),
        BlocProvider<KathaBookmarkBloc>(
          create: (_) => sl<KathaBookmarkBloc>(),
        ),
        BlocProvider<KathaReportBloc>(
          create: (_) => sl<KathaReportBloc>(),
        ),
      ],
      child: BlocListener<LocaleBloc, LocaleState>(
        listenWhen: (previous, current) =>
            previous.storyLanguage != current.storyLanguage ||
            previous.locale != current.locale,
        listener: (context, localeState) {
          context.read<KathaHomeBloc>().add(const LoadKathaHomeEvent());
          StoryReminder().refresh(localeState.locale);
        },
        child: BlocBuilder<LocaleBloc, LocaleState>(
          builder: (context, localeState) {
          return MaterialApp.router(
            title: AppStrings.appNameEng,
            debugShowCheckedModeBanner: false,
            locale: localeState.locale,
            supportedLocales: AppLocale.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              FallbackMaterialLocalizationsDelegate(),
              FallbackCupertinoLocalizationsDelegate(),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: ThemeData(
              useMaterial3: true,
              fontFamily: AppTypography.bodyFamily,
              fontFamilyFallback: AppTypography.fontFallbacks,
              scaffoldBackgroundColor: AppColors.pearlSurface,
              colorScheme: ColorScheme.fromSeed(
                seedColor: AppColors.saffron,
                primary: AppColors.saffron,
                secondary: AppColors.templeMaroon,
                surface: AppColors.pearlSurface,
              ),
            ),
            routerConfig: appRouter,
          );
        },
      ),
    ),
  );
  }
}
