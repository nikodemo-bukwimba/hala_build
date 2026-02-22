// lib/features/auth/domain/entities/user.dart

import 'package:equatable/equatable.dart';

/// Core user entity.
/// Pure Dart — no Flutter, no Drift, no HTTP imports.
class User extends Equatable {
  final int? id;
  final String name;
  final String email;

  const User({
    this.id,
    required this.name,
    required this.email,
  });

  @override
  List<Object?> get props => [id, name, email];
}