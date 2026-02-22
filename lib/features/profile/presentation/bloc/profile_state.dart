// lib/features/profile/presentation/bloc/profile_state.dart

import 'package:equatable/equatable.dart';
import '../../domain/entities/profile.dart';

abstract class ProfileState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ProfileInitial extends ProfileState {}

class ProfileLoading extends ProfileState {}

/// Profile loaded successfully — UI renders this.
class ProfileLoaded extends ProfileState {
  final Profile profile;

  ProfileLoaded(this.profile);

  @override
  List<Object?> get props => [profile];
}

/// Profile update in progress — save button shows spinner.
class ProfileUpdating extends ProfileState {
  final Profile profile; // keep showing current data while saving

  ProfileUpdating(this.profile);

  @override
  List<Object?> get props => [profile];
}

/// Update completed successfully.
class ProfileUpdateSuccess extends ProfileState {
  final Profile profile;
  final String message;

  ProfileUpdateSuccess({required this.profile, required this.message});

  @override
  List<Object?> get props => [profile, message];
}

class ProfileError extends ProfileState {
  final String message;

  ProfileError(this.message);

  @override
  List<Object?> get props => [message];
}

class ProfileUpdateError extends ProfileState {
  final Profile profile; // keep showing profile even if update failed
  final String message;

  ProfileUpdateError({required this.profile, required this.message});

  @override
  List<Object?> get props => [profile, message];
}