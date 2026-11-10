import 'package:get_it/get_it.dart';
import '../analytics/app_analytics_service.dart';
import '../network/api_service.dart';
import '../network/dio_client.dart';
import '../../features/deities/data/datasources/deity_local_datasource.dart';
import '../../features/deities/data/datasources/deity_remote_datasource.dart';
import '../../features/deities/data/repositories/deity_repository_impl.dart';
import '../../features/deities/domain/repositories/deity_repository.dart';
import '../../features/deities/domain/usecases/get_deities_usecase.dart';
import '../../features/deities/presentation/bloc/deity_bloc.dart';
import '../../features/home/presentation/bloc/home_bloc.dart';
import '../../features/library/data/datasources/library_local_datasource.dart';
import '../../features/library/data/datasources/library_remote_datasource.dart';
import '../../features/library/data/repositories/library_repository_impl.dart';
import '../../features/library/domain/repositories/library_repository.dart';
import '../../features/library/domain/usecases/get_search_suggestions_usecase.dart';
import '../../features/library/domain/usecases/get_works_usecase.dart';
import '../../features/library/domain/usecases/search_works_usecase.dart';
import '../../features/library/presentation/bloc/library_bloc.dart';
import '../../features/navigation/presentation/bloc/navigation_bloc.dart';
import '../../features/reader/presentation/bloc/reader_bloc.dart';
import '../../features/search/presentation/bloc/search_bloc.dart';
import '../../features/settings/presentation/bloc/settings_bloc.dart';
import '../localization/bloc/locale_bloc.dart';
import '../../features/katha/data/datasources/katha_local_datasource.dart';
import '../../features/katha/data/datasources/katha_remote_datasource.dart';
import '../../features/katha/data/repositories/katha_repository_impl.dart';
import '../../features/katha/domain/repositories/katha_repository.dart';
import '../../features/katha/domain/usecases/get_katha_home_usecase.dart';
import '../../features/katha/domain/usecases/get_katha_universe_usecase.dart';
import '../../features/katha/domain/usecases/get_katha_story_usecase.dart';
import '../../features/katha/domain/usecases/get_katha_feed_usecase.dart';
import '../../features/katha/domain/usecases/katha_bookmark_usecase.dart';
import '../../features/katha/domain/usecases/katha_reading_position_usecase.dart';
import '../../features/katha/domain/usecases/submit_katha_report_usecase.dart';
import '../../features/katha/domain/usecases/search_katha_usecase.dart';
import '../../features/katha/presentation/bloc/home/katha_home_bloc.dart';
import '../../features/katha/presentation/bloc/universe/katha_universe_bloc.dart';
import '../../features/katha/presentation/bloc/reader/katha_reader_bloc.dart';
import '../../features/katha/presentation/bloc/bookmark/katha_bookmark_bloc.dart';
import '../../features/katha/presentation/bloc/report/katha_report_bloc.dart';

final sl = GetIt.instance;

Future<void> initServiceLocator({DioClient? customDioClient}) async {
  // Network & Dio API Service
  sl.registerLazySingleton<DioClient>(() => customDioClient ?? DioClient());
  sl.registerLazySingleton<ApiService>(() => ApiServiceImpl(dioClient: sl()));
  sl.registerLazySingleton<AppAnalyticsService>(
    () => AppAnalyticsServiceImpl(dioClient: sl()),
  );

  // Navigation & Localization
  sl.registerFactory<NavigationBloc>(() => NavigationBloc());
  sl.registerLazySingleton<LocaleBloc>(() => LocaleBloc(dioClient: sl())..add(const LoadSavedLocaleEvent()));

  // Data sources
  sl.registerLazySingleton<LibraryLocalDataSource>(
    () => LibraryLocalDataSourceImpl(),
  );
  sl.registerLazySingleton<LibraryRemoteDataSource>(
    () => LibraryRemoteDataSourceImpl(apiService: sl()),
  );
  sl.registerLazySingleton<DeityLocalDataSource>(
    () => DeityLocalDataSourceImpl(),
  );
  sl.registerLazySingleton<DeityRemoteDataSource>(
    () => DeityRemoteDataSourceImpl(apiService: sl()),
  );

  // Repositories
  sl.registerLazySingleton<LibraryRepository>(
    () => LibraryRepositoryImpl(sl(), remoteDataSource: sl()),
  );
  sl.registerLazySingleton<DeityRepository>(
    () => DeityRepositoryImpl(sl(), remoteDataSource: sl()),
  );

  // Use cases
  sl.registerLazySingleton(() => GetWorksUseCase(sl()));
  sl.registerLazySingleton(() => SearchWorksUseCase(sl()));
  sl.registerLazySingleton(() => GetSearchSuggestionsUseCase(sl()));
  sl.registerLazySingleton(() => GetDeitiesUseCase(sl()));

  // Blocs
  sl.registerFactory<HomeBloc>(
    () => HomeBloc(getWorksUseCase: sl(), getDeitiesUseCase: sl()),
  );
  sl.registerFactory<DeityBloc>(
    () => DeityBloc(getDeitiesUseCase: sl()),
  );
  sl.registerFactory<LibraryBloc>(
    () => LibraryBloc(getWorksUseCase: sl(), searchWorksUseCase: sl()),
  );
  sl.registerFactory<ReaderBloc>(
    () => ReaderBloc(libraryRepository: sl(), analyticsService: sl()),
  );
  sl.registerFactory<SearchBloc>(
    () => SearchBloc(
      getSearchSuggestionsUseCase: sl(),
      searchWorksUseCase: sl(),
      getWorksUseCase: sl(),
    ),
  );
  sl.registerFactory<SettingsBloc>(
    () => SettingsBloc(apiService: sl()),
  );

  // KATHA Feature Registrations
  sl.registerLazySingleton<KathaLocalDataSource>(() => KathaLocalDataSourceImpl());
  sl.registerLazySingleton<KathaRemoteDataSource>(
    () => KathaRemoteDataSourceImpl(dioClient: sl()),
  );
  sl.registerLazySingleton<KathaRepository>(
    () => KathaRepositoryImpl(
      localDataSource: sl(),
      remoteDataSource: sl(),
    ),
  );
  sl.registerLazySingleton(() => GetKathaHomeUseCase(sl()));
  sl.registerLazySingleton(() => GetKathaUniverseUseCase(sl()));
  sl.registerLazySingleton(() => GetKathaStoryUseCase(sl()));
  sl.registerLazySingleton(() => GetKathaFeedUseCase(sl()));
  sl.registerLazySingleton(() => KathaBookmarkUseCase(sl()));
  sl.registerLazySingleton(() => KathaReadingPositionUseCase(sl()));
  sl.registerLazySingleton(() => SubmitKathaReportUseCase(sl()));
  sl.registerLazySingleton(() => SearchKathaUseCase(sl()));

  sl.registerFactory<KathaHomeBloc>(() => KathaHomeBloc(getKathaHomeUseCase: sl()));
  sl.registerFactory<KathaUniverseBloc>(() => KathaUniverseBloc(getKathaUniverseUseCase: sl()));
  sl.registerFactory<KathaReaderBloc>(
    () => KathaReaderBloc(
      getKathaStoryUseCase: sl(),
      getKathaFeedUseCase: sl(),
      readingPositionUseCase: sl(),
      bookmarkUseCase: sl(),
    ),
  );
  sl.registerFactory<KathaBookmarkBloc>(() => KathaBookmarkBloc(bookmarkUseCase: sl()));
  sl.registerFactory<KathaReportBloc>(() => KathaReportBloc(submitReportUseCase: sl()));
}
