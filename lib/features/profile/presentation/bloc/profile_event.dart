// lib/features/profile/presentation/bloc/profile_event.dart

import 'package:equatable/equatable.dart';

abstract class ProfileEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

/// Triggered on page load — fetches profile from cache then remote.
class ProfileFetchRequested extends ProfileEvent {}

/// Triggered when user saves profile edits.
class ProfileUpdateRequested extends ProfileEvent {
  final String name;
  final String email;
  final String phoneNumber;

  ProfileUpdateRequested({
    required this.name,
    required this.email,
    required this.phoneNumber,
  });

  @override
  List<Object?> get props => [name, email, phoneNumber];
}