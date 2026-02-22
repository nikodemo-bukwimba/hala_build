// lib/features/auth/data/models/user_model.dart

import '../../domain/entities/user.dart';

/// Data-layer representation of a User.
/// Extends the domain entity and handles JSON deserialization
/// from the Laravel API response.
class UserModel extends User {
  const UserModel({
    super.id,
    required super.name,
    required super.email,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int?,
      name: (json['name'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
      };

  /// Convert back to a pure domain entity when needed.
  User toEntity() => User(id: id, name: name, email: email);
}