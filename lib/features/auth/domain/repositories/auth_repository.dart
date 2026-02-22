// lib/features/auth/domain/repositories/auth_repository.dart

import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/user.dart';

/// Abstract contract for authentication operations.
/// The domain layer depends on this interface — never on implementations.
abstract class AuthRepository {
  /// Authenticates the user against the remote API.
  /// On success, token is persisted in secure storage.
  Future<Either<Failure, User>> login({
    required String email,
    required String password,
  });

  /// Registers a new user and auto-logs them in.
  /// On success, token is persisted in secure storage.
  Future<Either<Failure, User>> register({
    required String name,
    required String email,
    required String password,
  });

  /// Calls the remote logout endpoint and wipes all local tokens.
  Future<Either<Failure, void>> logout();

  /// Returns true if a valid token exists in secure storage.
  Future<bool> isLoggedIn();
}