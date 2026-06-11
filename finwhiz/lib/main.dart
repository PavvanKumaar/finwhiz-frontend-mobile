import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Force portrait on phones; remove to allow landscape on tablets
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Transparent status bar — works on both iOS and Android
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
  ));

  runApp(const FinWhizApp());
}

class FinWhizApp extends StatelessWidget {
  const FinWhizApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'FinWhiz',
      debugShowCheckedModeBanner: false,

      // ── Theme ────────────────────────────────────────────────────────────
      theme: AppTheme.light,
      // TODO: add AppTheme.dark when needed
      // darkTheme: AppTheme.dark,
      themeMode: ThemeMode.light,

      // ── Routing ──────────────────────────────────────────────────────────
      routerConfig: appRouter,
    );
  }
}
