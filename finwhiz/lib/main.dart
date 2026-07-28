import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'core/auth/auth_state.dart';
import 'core/providers/auth_provider.dart';
import 'core/providers/currency_provider.dart';
import 'core/providers/finance_provider.dart';
import 'core/providers/theme_provider.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/auth_provider.dart';
import 'features/auth/auth_service.dart';

import '../../core/providers/tracker_provider.dart';


void main() {
  runApp(const FinWhizApp());
}

class FinWhizApp extends StatefulWidget {
  const FinWhizApp({super.key});

  @override
  State<FinWhizApp> createState() => _FinWhizAppState();
}

class _FinWhizAppState extends State<FinWhizApp> {
  late final AuthProvider _authProvider;
  late final FinanceProvider _financeProvider;
  late final TrackerProvider _trackerProvider;
  late final GoRouter _router;
  bool _lastWasAuthenticated = false;

  @override
  void initState() {
    super.initState();
    _authProvider = AuthProvider();
    _financeProvider = FinanceProvider();
    _trackerProvider = TrackerProvider();
    _router = AppRouter.build(_authProvider);
    _authProvider.addListener(_onAuthChanged);
    _authProvider.validateSession();
  }

  // AuthProvider notifies on every isLoading toggle, not just status
  // transitions (e.g. register() delegates to login(), each with its own
  // loading notify) — guard on the edge so data isn't fetched/created twice.
  void _onAuthChanged() {
    final isAuthenticated = _authProvider.state.isAuthenticated;
    if (isAuthenticated && !_lastWasAuthenticated) {
      _financeProvider.loadTransactions();
      _trackerProvider.loadAll();
    }
    _lastWasAuthenticated = isAuthenticated;
  }

  @override
  void dispose() {
    _authProvider.removeListener(_onAuthChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _authProvider),
        ChangeNotifierProvider.value(value: _financeProvider),
        ChangeNotifierProvider.value(value: _trackerProvider),
        ChangeNotifierProvider(create: (_) => CurrencyProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          final authProvider = context.watch<AuthProvider>();
          return MaterialApp.router(
            title: 'FinWhiz',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            routerConfig: _router,
            debugShowCheckedModeBanner: false,
            builder: (context, routedChild) {
              final authState = authProvider.state;
              if (authState is AuthInitial || authState is AuthValidating) {
                return const _SplashScreen();
              }
              return routedChild!;
            },
          );
        },
      ),
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
