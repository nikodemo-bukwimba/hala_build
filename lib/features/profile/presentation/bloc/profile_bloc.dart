// lib/features/profile/presentation/bloc/profile_bloc.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/usecases/fetch_profile.dart';
import '../../domain/usecases/update_profile.dart';
import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final FetchProfile fetchProfile;
  final UpdateProfile updateProfile;

  ProfileBloc({required this.fetchProfile, required this.updateProfile})
    : super(ProfileInitial()) {
    on<ProfileFetchRequested>(_onFetchRequested);
    on<ProfileUpdateRequested>(_onUpdateRequested);
  }

  Future<void> _onFetchRequested(
    ProfileFetchRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoading());

    final result = await fetchProfile(NoParams());

    result.fold(
      (failure) => emit(ProfileError(failure.message)),
      (profile) => emit(ProfileLoaded(profile)),
    );
  }

  Future<void> _onUpdateRequested(
    ProfileUpdateRequested event,
    Emitter<ProfileState> emit,
  ) async {
    // Keep current profile visible while saving
    final currentProfile = state is ProfileLoaded
        ? (state as ProfileLoaded).profile
        : state is ProfileUpdateError
        ? (state as ProfileUpdateError).profile
        : null;

    if (currentProfile != null) emit(ProfileUpdating(currentProfile));

    final result = await updateProfile(
      UpdateProfileParams(
        name: event.name,
        email: event.email,
        phoneNumber: event.phoneNumber,
      ),
    );

    result.fold(
      (failure) => emit(
        ProfileUpdateError(profile: currentProfile!, message: failure.message),
      ),
      (profile) => emit(
        ProfileUpdateSuccess(
          profile: profile,
          message: 'Profile updated successfully',
        ),
      ),
    );
  }
}
