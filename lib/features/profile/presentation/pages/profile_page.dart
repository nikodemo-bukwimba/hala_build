// lib/features/profile/presentation/pages/profile_page.dart
//
// R7: This page displays PII (name, email, phone).
// FLAG_SECURE to be applied when security slice is migrated.
//
// No Scaffold / Material here — _DesktopShell in app_router.dart provides
// the surface on desktop. Adding one here caused a double top bar.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';
import '../widgets/profile_left_panel.dart';
import '../widgets/profile_center_panel.dart';
import '../widgets/profile_right_panel.dart';
import '../widgets/profile_compact_layout.dart';
import '../widgets/resizable_divider.dart';
import '../../domain/entities/profile.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  double _leftPanelWidth = 280.0;
  double _rightPanelWidth = 320.0;
  double _wideRightWidth = 300.0;

  static const double _minLeft = 200.0;
  static const double _maxLeft = 400.0;
  static const double _minRight = 250.0;
  static const double _maxRight = 500.0;

  @override
  void initState() {
    super.initState();
    _loadPanelWidths();
    context.read<ProfileBloc>().add(ProfileFetchRequested());
  }

  Future<void> _loadPanelWidths() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _leftPanelWidth = prefs.getDouble('profile_left_panel_width') ?? 280.0;
      _rightPanelWidth = prefs.getDouble('profile_right_panel_width') ?? 320.0;
      _wideRightWidth = prefs.getDouble('profile_wide_right_width') ?? 300.0;
    });
  }

  Future<void> _savePanelWidths() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('profile_left_panel_width', _leftPanelWidth);
    await prefs.setDouble('profile_right_panel_width', _rightPanelWidth);
    await prefs.setDouble('profile_wide_right_width', _wideRightWidth);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        if (state is ProfileInitial || state is ProfileLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is ProfileError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: 16),
                Text(state.message),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () =>
                      context.read<ProfileBloc>().add(ProfileFetchRequested()),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        final profile = _resolveProfile(state);
        if (profile == null) return const SizedBox.shrink();

        return LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth > 1200) {
              return _buildVeryWideLayout(profile);
            } else if (constraints.maxWidth > 800) {
              return _buildWideLayout(profile);
            } else {
              return ProfileCompactLayout(profile: profile);
            }
          },
        );
      },
    );
  }

  Profile? _resolveProfile(ProfileState state) {
    if (state is ProfileLoaded) return state.profile;
    if (state is ProfileUpdating) return state.profile;
    if (state is ProfileUpdateSuccess) return state.profile;
    if (state is ProfileUpdateError) return state.profile;
    return null;
  }

  Widget _buildVeryWideLayout(Profile profile) {
    return Row(
      children: [
        SizedBox(
          width: _leftPanelWidth,
          child: ProfileLeftPanel(
            profile: profile,
            onRefresh: () =>
                context.read<ProfileBloc>().add(ProfileFetchRequested()),
          ),
        ),
        ResizableDivider(
          onDragUpdate: (dx) => setState(() {
            _leftPanelWidth = (_leftPanelWidth + dx).clamp(_minLeft, _maxLeft);
          }),
          onDragEnd: _savePanelWidths,
        ),
        Expanded(child: ProfileCenterPanel(profile: profile, showHeader: true)),
        ResizableDivider(
          onDragUpdate: (dx) => setState(() {
            _rightPanelWidth = (_rightPanelWidth - dx).clamp(
              _minRight,
              _maxRight,
            );
          }),
          onDragEnd: _savePanelWidths,
        ),
        SizedBox(
          width: _rightPanelWidth,
          child: ProfileRightPanel(profile: profile),
        ),
      ],
    );
  }

  Widget _buildWideLayout(Profile profile) {
    return Row(
      children: [
        Expanded(
          child: ProfileCenterPanel(profile: profile, showHeader: false),
        ),
        ResizableDivider(
          onDragUpdate: (dx) => setState(() {
            _wideRightWidth = (_wideRightWidth - dx).clamp(
              _minRight,
              _maxRight,
            );
          }),
          onDragEnd: _savePanelWidths,
        ),
        SizedBox(
          width: _wideRightWidth,
          child: ProfileRightPanel(profile: profile),
        ),
      ],
    );
  }
}
