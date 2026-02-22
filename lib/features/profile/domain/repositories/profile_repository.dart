// lib/features/profile/domain/repositories/profile_repository.dart

import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/profile.dart';

abstract class ProfileRepository {
  /// Fetch the current user's profile.
  /// Reads from local encrypted cache first; syncs from remote in background.
  Future<Either<Failure, Profile>> fetchProfile();

  /// Update name, email, and phone number.
  /// Validates input, pushes to remote API, updates local cache on success.
  Future<Either<Failure, Profile>> updateProfile({
    required String name,
    required String email,
    required String phoneNumber,
  });
}