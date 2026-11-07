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
}
