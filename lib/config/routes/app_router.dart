// lib/config/routes/app_router.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:bitsdojo_window/bitsdojo_window.dart';

import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/profile/presentation/bloc/profile_bloc.dart';
import '../di/injection_container.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/login',
  routes: [
    // ── Auth routes — full screen, no window chrome ───────────────────────
    // AuthBloc provided here directly so GoRouter's context can find it.
    GoRoute(
      path: '/login',
      name: 'login',
      builder: (context, state) => BlocProvider<AuthBloc>(
        create: (_) => sl<AuthBloc>(),
        child: const LoginPage(),
      ),
    ),
    GoRoute(
      path: '/register',
      name: 'register',
      builder: (context, state) => BlocProvider<AuthBloc>(
        create: (_) => sl<AuthBloc>(),
        child: const RegisterPage(),
      ),
    ),

    // ── App routes — wrapped in window chrome on desktop ──────────────────
    GoRoute(
      path: '/profile',
      name: 'profile',
      builder: (context, state) => _withWindowChrome(
        BlocProvider<ProfileBloc>(
          create: (_) => sl<ProfileBloc>(),
          child: const ProfilePage(),
        ),
      ),
    ),
    // TODO: '/dashboard' added in dashboard migration slice
  ],
);

/// Wraps [child] in the desktop window chrome on Windows/Linux/macOS.
/// On mobile returns the child unchanged.
Widget _withWindowChrome(Widget child) {
  final isDesktop = Platform.isWindows || Platform.isLinux || Platform.isMacOS;
  if (!isDesktop) return child;
  return _DesktopShell(child: child);
}

// ── Desktop window chrome ─────────────────────────────────────────────────────

class _DesktopShell extends StatelessWidget {
  final Widget child;
  const _DesktopShell({required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: WindowBorder(
        color: Theme.of(context).primaryColor,
        width: 1,
        child: Column(
          children: [
            WindowTitleBarBox(
              child: Container(
                color: Theme.of(context).colorScheme.surfaceContainerLow,
                child: Row(
                  children: [
                    Expanded(
                      child: MoveWindow(
                        child: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            'HALA Build',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const _WindowButtons(),
                  ],
                ),
              ),
            ),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}

class _WindowButtons extends StatelessWidget {
  const _WindowButtons();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    final buttonColors = WindowButtonColors(
      iconNormal: cs.onSurface,
      mouseOver: cs.onSurface.withValues(alpha: 0.1),
      mouseDown: cs.onSurface.withValues(alpha: 0.2),
      iconMouseOver: cs.onSurface,
      iconMouseDown: cs.onSurface,
    );

    final closeColors = WindowButtonColors(
      mouseOver: const Color(0xFFD32F2F),
      mouseDown: const Color(0xFFB71C1C),
      iconNormal: cs.onSurface,
      iconMouseOver: cs.onSurface,
    );

    return Row(
      children: [
        MinimizeWindowButton(colors: buttonColors),
        MaximizeWindowButton(colors: buttonColors),
        CloseWindowButton(colors: closeColors),
      ],
    );
  }
}
