// lib/app.dart

import 'package:flutter/material.dart';
import 'config/routes/app_router.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Hala Build',
      routerConfig: appRouter,
      // No global builder — window chrome is applied per-route inside app_router.dart
    );
  }
}