import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/editor/data/repositories/editor_repository_impl.dart';
import '../../features/editor/domain/repositories/editor_repository.dart';
import '../../features/editor/presentation/bloc/editor_bloc.dart';
import '../../features/gallery/data/datasources/media_local_datasource.dart';
import '../../features/gallery/data/repositories/gallery_repository_impl.dart';
import '../../features/gallery/domain/repositories/gallery_repository.dart';
import '../../features/gallery/domain/usecases/delete_media_items.dart';
import '../../features/gallery/domain/usecases/get_albums.dart';
import '../../features/gallery/domain/usecases/get_media_items.dart';
import '../../features/gallery/presentation/bloc/gallery_bloc.dart';
import '../../features/gallery/presentation/bloc/slideshow_cubit.dart';
import '../../features/settings/presentation/cubit/theme_cubit.dart';
import '../../features/vault/data/datasources/vault_local_datasource.dart';
import '../../features/vault/data/repositories/vault_repository_impl.dart';
import '../../features/vault/domain/repositories/vault_repository.dart';
import '../../features/vault/presentation/bloc/vault_bloc.dart';
import '../ads/ad_config_service.dart';
import '../services/analytics_service.dart';
import '../services/crashlytics_service.dart';
import '../services/permission_service.dart';
import '../services/wallpaper_service.dart';

final GetIt sl = GetIt.instance;

Future<void> initDependencies({required bool isFirebaseAvailable}) async {
  // External singletons
  final prefs = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(prefs);
  sl.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(),
  );
  sl.registerLazySingleton<LocalAuthentication>(() => LocalAuthentication());

  // Core services
  sl.registerLazySingleton<AnalyticsService>(
    () => AnalyticsService(isFirebaseAvailable: isFirebaseAvailable),
  );
  final adConfigService = AdConfigService(
    isFirebaseAvailable: isFirebaseAvailable,
    analytics: sl<AnalyticsService>(),
  );
  await adConfigService.initialize();
  sl.registerSingleton<AdConfigService>(adConfigService);
  sl.registerLazySingleton<CrashlyticsService>(
    () => CrashlyticsService(isFirebaseAvailable: isFirebaseAvailable),
  );
  sl.registerLazySingleton<MediaPermissionService>(
    () => MediaPermissionService(),
  );
  sl.registerLazySingleton<WallpaperService>(() => WallpaperService());

  // Data sources
  sl.registerLazySingleton<MediaLocalDataSource>(
    () => MediaLocalDataSource(sl()),
  );
  sl.registerLazySingleton<VaultLocalDataSource>(
    () => VaultLocalDataSource(
      secureStorage: sl(),
      localAuth: sl(),
    ),
  );

  // Repositories
  sl.registerLazySingleton<GalleryRepository>(
    () => GalleryRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<VaultRepository>(
    () => VaultRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<EditorRepository>(
    () => EditorRepositoryImpl(),
  );

  // Use cases
  sl.registerLazySingleton<GetAlbums>(() => GetAlbums(sl()));
  sl.registerLazySingleton<GetMediaItems>(() => GetMediaItems(sl()));
  sl.registerLazySingleton<DeleteMediaItems>(() => DeleteMediaItems(sl()));

  // BLoCs / Cubits
  sl.registerFactory<ThemeCubit>(
    () => ThemeCubit(
      preferences: sl(),
      analytics: sl(),
    )..loadPreferences(),
  );
  sl.registerFactory<GalleryBloc>(
    () => GalleryBloc(
      repository: sl(),
      getAlbums: sl(),
      getMediaItems: sl(),
      deleteMediaItems: sl(),
      wallpaperService: sl(),
      analytics: sl(),
      crashlytics: sl(),
    ),
  );
  sl.registerFactory<SlideshowCubit>(
    () => SlideshowCubit(analytics: sl()),
  );
  sl.registerFactory<VaultBloc>(
    () => VaultBloc(
      repository: sl(),
      analytics: sl(),
      crashlytics: sl(),
    ),
  );
  sl.registerFactory<EditorBloc>(
    () => EditorBloc(
      repository: sl(),
      analytics: sl(),
      crashlytics: sl(),
    ),
  );
}
