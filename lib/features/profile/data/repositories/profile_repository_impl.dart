// lib/features/profile/data/repositories/profile_repository_impl.dart
//
// OFFLINE-FIRST: Profile data comes from the user data cached during login.
// The backend /profile endpoint does not exist yet.
// When it is built, re-enable the remoteDataSource calls below.

import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../features/auth/data/datasources/auth_local_datasource.dart';
import '../../domain/entities/profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../models/profile_model.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final AuthLocalDataSource authLocalDataSource;

  // TODO: inject ProfileRemoteDataSource when /api/profile endpoint is built
  // final ProfileRemoteDataSource remoteDataSource;

  ProfileRepositoryImpl({required this.authLocalDataSource});

  @override
  Future<Either<Failure, Profile>> fetchProfile() async {
    try {
      final userData = await authLocalDataSource.readUserData();

      if (userData == null) {
        return Left(CacheFailure('No user data found. Please log in again.'));
      }

      final profile = ProfileModel.fromJson(userData);
      return Right(profile);
    } catch (e) {
      return Left(GenericFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Profile>> updateProfile({
    required String name,
    required String email,
    required String phoneNumber,
  }) async {
    try {
      // Read current data, merge changes, write back to local cache
      final current = await authLocalDataSource.readUserData() ?? {};

      final updated = {
        ...current,
        'name': name,
        'email': email,
        'phone_number': phoneNumber,
      };

      await authLocalDataSource.saveUserData(updated);

      final profile = ProfileModel.fromJson(updated);
      return Right(profile);

      // TODO: when /api/profile PUT endpoint exists:
      // final remote = await remoteDataSource.updateProfile(...);
      // await authLocalDataSource.saveUserData(remote.toJson());
      // return Right(remote);
    } catch (e) {
      return Left(GenericFailure(e.toString()));
    }
  }
}
