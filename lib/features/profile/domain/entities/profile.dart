// lib/features/profile/domain/entities/profile.dart

import 'package:equatable/equatable.dart';

/// Core profile entity — pure Dart, no framework dependencies.
/// Contains PII fields: name, email, phone → R2: encrypted storage required.
class Profile extends Equatable {
  final int id;
  final String name;
  final String email;
  final String phoneNumber;
  final String subscriptionPlan;
  final bool hasActiveSubscription;
  final int daysRemaining;
  final String? expiryDate;
  final int? currentPlanId;

  const Profile({
    required this.id,
    required this.name,
    required this.email,
    required this.phoneNumber,
    required this.subscriptionPlan,
    required this.hasActiveSubscription,
    required this.daysRemaining,
    this.expiryDate,
    this.currentPlanId,
  });

  /// First character of name, uppercased — for avatar display.
  String get avatarLetter =>
      name.isNotEmpty ? name[0].toUpperCase() : 'U';

  /// First word of name — for compact display.
  String get firstName => name.split(' ').first;

  Profile copyWith({
    String? name,
    String? email,
    String? phoneNumber,
  }) {
    return Profile(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      subscriptionPlan: subscriptionPlan,
      hasActiveSubscription: hasActiveSubscription,
      daysRemaining: daysRemaining,
      expiryDate: expiryDate,
      currentPlanId: currentPlanId,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        phoneNumber,
        subscriptionPlan,
        hasActiveSubscription,
        daysRemaining,
        expiryDate,
        currentPlanId,
      ];
}