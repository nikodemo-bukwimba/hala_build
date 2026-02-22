// lib/features/profile/domain/usecases/fetch_profile.dart

import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/profile.dart';
import '../repositories/profile_repository.dart';

/// Fetches the current authenticated user's profile.
/// No params required — identity comes from the stored token (R8: never trust
/// user_id from client; server reads sub claim from token).
class FetchProfile implements UseCase<Profile, NoParams> {
  final ProfileRepository repository;

  FetchProfile(this.repository);

  @override
  Future<Either<Failure, Profile>> call(NoParams params) {
    return repository.fetchProfile();
  }
}