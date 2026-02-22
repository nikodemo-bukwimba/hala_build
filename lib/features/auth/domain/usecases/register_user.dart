// lib/features/auth/domain/usecases/register_user.dart

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class RegisterUser implements UseCase<User, RegisterParams> {
  final AuthRepository repository;

  const RegisterUser(this.repository);

  @override
  Future<Either<Failure, User>> call(RegisterParams params) async {
    // ── Security gate ──────────────────────────────────────────────────────
    final name = params.name.trim();
    final email = params.email.trim();
    final password = params.password;

    if (name.isEmpty) {
      return const Left(ValidationFailure('Name is required'));
    }

    if (name.length > 100) {
      return const Left(ValidationFailure('Name is too long'));
    }

    // Reject dangerous characters (XSS / injection guard)
    if (RegExp(r'[<>"\'';]|--').hasMatch(name)) {
      return const Left(ValidationFailure('Name contains invalid characters'));
    }

    if (email.isEmpty) {
      return const Left(ValidationFailure('Email is required'));
    }

    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(email)) {
      return const Left(ValidationFailure('Enter a valid email address'));
    }

    if (email.length > 254) {
      return const Left(ValidationFailure('Email is too long'));
    }

    if (password.isEmpty) {
      return const Left(ValidationFailure('Password is required'));
    }

    if (password.length < 8) {
      return const Left(ValidationFailure('Password must be at least 8 characters'));
    }

    if (password.length > 128) {
      return const Left(ValidationFailure('Password is too long'));
    }

    // ── Delegate to repository ─────────────────────────────────────────────
    return repository.register(name: name, email: email, password: password);
  }
}

class RegisterParams extends Equatable {
  final String name;
  final String email;
  final String password;

  const RegisterParams({
    required this.name,
    required this.email,
    required this.password,
  });

  @override
  List<Object?> get props => [name, email, password];
}