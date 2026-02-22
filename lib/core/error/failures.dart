// lib/core/error/failures.dart

import 'package:equatable/equatable.dart';

/// Base class for all domain-layer failures.
/// Used as the Left side of Either<Failure, T>.
abstract class Failure extends Equatable {
  final String message;
  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

/// Remote API returned an error or was unreachable.
class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

/// Local database or secure storage read/write failed.
class CacheFailure extends Failure {
  const CacheFailure(super.message);
}

/// User is not authenticated or session has expired.
class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

/// UseCase security gate rejected the input.
class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

/// Catch-all for unexpected errors.
class GenericFailure extends Failure {
  const GenericFailure(super.message);
}