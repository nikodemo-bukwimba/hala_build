// lib/config/di/injection_container.dart

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import '../../core/network/dio_client.dart';

// Auth
import '../../features/auth/data/datasources/auth_local_datasource.dart';
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/login_user.dart';
import '../../features/auth/domain/usecases/logout_user.dart';
import '../../features/auth/domain/usecases/register_user.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';

// Profile
import '../../features/profile/data/repositories/profile_repository_impl.dart';
import '../../features/profile/domain/repositories/profile_repository.dart';
import '../../features/profile/domain/usecases/fetch_profile.dart';
import '../../features/profile/domain/usecases/update_profile.dart';
import '../../features/profile/presentation/bloc/profile_bloc.dart';

final GetIt sl = GetIt.instance;

Future<void> setupDependencies() async {
  // ── 1. Secure storage ─────────────────────────────────────────────────────
  sl.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(),
  );

  // ── 2. Auth local datasource ──────────────────────────────────────────────
  sl.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(sl<FlutterSecureStorage>()),
  );

  // ── 3. Shared Dio client ──────────────────────────────────────────────────
  sl.registerLazySingleton<Dio>(
    () => buildDioClient(sl<AuthLocalDataSource>()),
  );

  // ── 4. Auth remote datasource ─────────────────────────────────────────────
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(sl<Dio>()),
  );

  // ── 5. Auth repository ────────────────────────────────────────────────────
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl<AuthRemoteDataSource>(),
      localDataSource: sl<AuthLocalDataSource>(),
    ),
  );

  // ── 6. Auth use cases ─────────────────────────────────────────────────────
  sl.registerLazySingleton(() => LoginUser(sl<AuthRepository>()));
  sl.registerLazySingleton(() => RegisterUser(sl<AuthRepository>()));
  sl.registerLazySingleton(() => LogoutUser(sl<AuthRepository>()));

  // ── 7. Auth BLoC ──────────────────────────────────────────────────────────
  sl.registerFactory(
    () => AuthBloc(
      loginUser: sl<LoginUser>(),
      registerUser: sl<RegisterUser>(),
      logoutUser: sl<LogoutUser>(),
    ),
  );

  // ── 8. Profile repository ─────────────────────────────────────────────────
  // Reads from AuthLocalDataSource — no remote call until /api/profile exists
  sl.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(authLocalDataSource: sl<AuthLocalDataSource>()),
  );

  // ── 9. Profile use cases ──────────────────────────────────────────────────
  sl.registerLazySingleton(() => FetchProfile(sl<ProfileRepository>()));
  sl.registerLazySingleton(() => UpdateProfile(sl<ProfileRepository>()));

  // ── 10. Profile BLoC ──────────────────────────────────────────────────────
  sl.registerFactory(
    () => ProfileBloc(
      fetchProfile: sl<FetchProfile>(),
      updateProfile: sl<UpdateProfile>(),
    ),
  );
}
