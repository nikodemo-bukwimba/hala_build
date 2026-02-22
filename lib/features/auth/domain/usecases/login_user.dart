// lib/features/auth/domain/usecases/login_user.dart

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class LoginUser implements UseCase<User, LoginParams> {
  final AuthRepository repository;

  const LoginUser(this.repository);

  @override
  Future<Either<Failure, User>> call(LoginParams params) async {
    // ── Security gate ──────────────────────────────────────────────────────
    // This validation runs for ALL callers. UI validation is UX only.

    final emailTrimmed = params.email.trim();
    final password = params.password;

    if (emailTrimmed.isEmpty) {
      return const Left(ValidationFailure('Email is required'));
    }

    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(emailTrimmed)) {
      return const Left(ValidationFailure('Enter a valid email address'));
    }

    if (emailTrimmed.length > 254) {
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
    return repository.login(email: emailTrimmed, password: password);
  }
}

class LoginParams extends Equatable {
  final String email;
  final String password;

  const LoginParams({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}