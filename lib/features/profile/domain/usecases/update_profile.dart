// lib/features/profile/domain/usecases/update_profile.dart

import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/profile.dart';
import '../repositories/profile_repository.dart';

class UpdateProfileParams {
  final String name;
  final String email;
  final String phoneNumber;

  UpdateProfileParams({
    required this.name,
    required this.email,
    required this.phoneNumber,
  });
}

/// Updates the current user's profile information.
/// This is the SECURITY GATE — validation here is mandatory regardless of
/// what the UI layer checked (R5).
class UpdateProfile implements UseCase<Profile, UpdateProfileParams> {
  final ProfileRepository repository;

  UpdateProfile(this.repository);

  @override
  Future<Either<Failure, Profile>> call(UpdateProfileParams params) async {
    // Name
    if (params.name.trim().isEmpty) {
      return Left(ValidationFailure('Name is required'));
    }
    if (params.name.trim().length > 100) {
      return Left(ValidationFailure('Name must be under 100 characters'));
    }
    if (_containsDangerousChars(params.name)) {
      return Left(ValidationFailure('Name contains invalid characters'));
    }

    // Email
    if (params.email.trim().isEmpty) {
      return Left(ValidationFailure('Email is required'));
    }
    if (params.email.trim().length > 254) {
      return Left(ValidationFailure('Email is too long'));
    }
    if (!_isValidEmail(params.email.trim())) {
      return Left(ValidationFailure('Enter a valid email address'));
    }

    // Phone — optional but validated if provided
    if (params.phoneNumber.isNotEmpty) {
      if (params.phoneNumber.length > 20) {
        return Left(ValidationFailure('Phone number is too long'));
      }
      if (!_isValidPhone(params.phoneNumber)) {
        return Left(ValidationFailure('Enter a valid phone number'));
      }
    }

    return repository.updateProfile(
      name: params.name.trim(),
      email: params.email.trim(),
      phoneNumber: params.phoneNumber.trim(),
    );
  }

  bool _isValidEmail(String email) =>
      RegExp(r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$')
          .hasMatch(email);

  bool _isValidPhone(String phone) =>
      RegExp(r'^\+?[0-9\s\-()]{7,20}$').hasMatch(phone);

  // R5: reject XSS/injection characters
  bool _containsDangerousChars(String s) =>
      RegExp(r'[<>"\'';]|--').hasMatch(s);
}