// lib/features/auth/data/repositories/auth_repository_impl.dart

import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;

  const AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, User>> login({
    required String email,
    required String password,
  }) async {
    try {
      final data = await remoteDataSource.login(
        email: email,
        password: password,
      );

      final token = data['token'] as String;
      await localDataSource.saveToken(token);

      // Build user from response
      final userData = data['user'] is Map
          ? Map<String, dynamic>.from(data['user'] as Map)
          : <String, dynamic>{'email': email};

      final user = UserModel.fromJson(userData);

      // Cache user data locally so profile page can read it offline
      // without needing a separate /profile API endpoint
      await localDataSource.saveUserData(userData);

      return Right(user);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(GenericFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, User>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final data = await remoteDataSource.register(
        name: name,
        email: email,
        password: password,
      );

      final token = data['token'] as String;
      await localDataSource.saveToken(token);

      final userData = data['user'] is Map
          ? Map<String, dynamic>.from(data['user'] as Map)
          : <String, dynamic>{'name': name, 'email': email};

      final user = UserModel.fromJson(userData);

      // Cache user data locally
      await localDataSource.saveUserData(userData);

      return Right(user);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(GenericFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      final token = await localDataSource.readToken();
      if (token != null) {
        await remoteDataSource.logout(token: token);
      }
      // Always wipe local — even if server call failed
      await localDataSource.deleteToken();
      await localDataSource.clearUserData();
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(GenericFailure(e.toString()));
    }
  }

  @override
  Future<bool> isLoggedIn() async {
    try {
      final token = await localDataSource.readToken();
      return token != null && token.isNotEmpty;
    } catch (_) {
      return false;
    }
  }
}
