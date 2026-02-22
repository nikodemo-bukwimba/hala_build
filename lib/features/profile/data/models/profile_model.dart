// lib/features/profile/data/models/profile_model.dart

import '../../domain/entities/profile.dart';

/// Handles both:
/// - Flat login response: {id, name, email, phone_number, ...}
/// - Nested API response: {id, name, email, subscription: {plan_name, ...}}
class ProfileModel extends Profile {
  const ProfileModel({
    required super.id,
    required super.name,
    required super.email,
    required super.phoneNumber,
    required super.subscriptionPlan,
    required super.hasActiveSubscription,
    required super.daysRemaining,
    super.expiryDate,
    super.currentPlanId,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    // Handle nested subscription object (future API shape)
    final subscription = json['subscription'] is Map
        ? Map<String, dynamic>.from(json['subscription'] as Map)
        : null;

    return ProfileModel(
      id: _parseInt(json['id']) ?? 0,
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phoneNumber: json['phone_number'] as String? ?? '',
      // Subscription — from nested object if present, else flat fields
      subscriptionPlan:
          subscription?['plan_name'] as String? ??
          json['subscription_plan'] as String? ??
          json['subscription'] as String? ??
          'Free',
      hasActiveSubscription:
          subscription?['is_active'] as bool? ??
          (json['has_active_subscription'] == true ||
              json['has_active_subscription'] == 1),
      daysRemaining:
          _parseInt(subscription?['days_remaining']) ??
          _parseInt(json['days_remaining']) ??
          0,
      expiryDate:
          subscription?['expiry_date'] as String? ??
          json['expiry_date'] as String?,
      currentPlanId:
          _parseInt(subscription?['plan_id']) ??
          _parseInt(json['current_plan_id']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'phone_number': phoneNumber,
    'subscription_plan': subscriptionPlan,
    'has_active_subscription': hasActiveSubscription ? 1 : 0,
    'days_remaining': daysRemaining,
    'expiry_date': expiryDate,
    'current_plan_id': currentPlanId,
  };

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }
}
