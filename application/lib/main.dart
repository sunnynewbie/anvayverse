import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/analytics/app_analytics_service.dart';
import 'core/constants/app_colors.dart';
import 'core/constants/app_strings.dart';
import 'core/widgets/custom_error_widget.dart';
import 'core/di/injection.dart';
import 'core/localization/app_locale.dart';
import 'core/localization/app_localizations.dart';
import 'core/localization/fallback_localizations_delegate.dart';
import 'core/localization/bloc/locale_bloc.dart';
import 'core/router/app_router.dart';
import 'features/deities/presentation/bloc/deity_bloc.dart';
import 'features/home/presentation/bloc/home_bloc.dart';
import 'features/library/presentation/bloc/library_bloc.dart';
import 'features/navigation/presentation/bloc/navigation_bloc.dart';
import 'features/reader/presentation/bloc/reader_bloc.dart';
import 'features/search/presentation/bloc/search_bloc.dart';
import 'features/settings/presentation/bloc/settings_bloc.dart';
import 'features/katha/presentation/bloc/home/katha_home_bloc.dart';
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
        BlocProvider<HomeBloc>(
          create: (_) => sl<HomeBloc>(),
        ),
        BlocProvider<DeityBloc>(
          create: (_) => sl<DeityBloc>(),
        ),
        BlocProvider<LibraryBloc>(
          create: (_) => sl<LibraryBloc>(),
        ),
        BlocProvider<ReaderBloc>(
          create: (_) => sl<ReaderBloc>(),
        ),
        BlocProvider<SearchBloc>(
          create: (_) => sl<SearchBloc>(),
        ),
        BlocProvider<SettingsBloc>(
          create: (_) => sl<SettingsBloc>(),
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
            previous.locale.languageCode != current.locale.languageCode,
        listener: (context, localeState) {
          final lang = localeState.locale.languageCode;
          context.read<HomeBloc>().add(LoadHomeFeedEvent(languageCode: lang));
          context.read<DeityBloc>().add(LoadDeitiesEvent(languageCode: lang));
          context.read<LibraryBloc>().add(LoadWorksEvent(languageCode: lang));
          context.read<SearchBloc>().add(LoadSearchSuggestionsEvent(languageCode: lang));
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
