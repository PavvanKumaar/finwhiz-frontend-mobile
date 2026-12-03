import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'core/auth/auth_state.dart';
import 'core/network/placeholder_interceptors.dart';
import 'core/providers/auth_provider.dart';
import 'core/providers/currency_provider.dart';
import 'core/providers/finance_provider.dart';
import 'core/providers/theme_provider.dart';
import 'core/providers/tracker_provider.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';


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
    } else if (!isAuthenticated && _lastWasAuthenticated) {
      PlaceholderStatus.clear();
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
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: _authProvider),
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
              if (!authState.isAuthenticated) return routedChild!;
              return _SampleDataBanner(child: routedChild!);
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

/// Thin strip above the app telling the user the numbers on screen are
/// placeholders — either the demo account, or a real account whose backend
/// couldn't be reached.
class _SampleDataBanner extends StatelessWidget {
  const _SampleDataBanner({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        PlaceholderStatus.demoActive,
        PlaceholderStatus.showingFallback,
      ]),
      builder: (context, _) {
        final demo = PlaceholderStatus.demoActive.value;
        final fallback = PlaceholderStatus.showingFallback.value;
        if (!demo && !fallback) return child;
        final message = demo
            ? 'Demo account — showing sample data'
            : "Can't reach the server — showing sample data";
        final scheme = Theme.of(context).colorScheme;
        return Column(
          children: [
            Material(
              color: demo ? scheme.secondaryContainer : scheme.errorContainer,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: Row(
                    children: [
                      Icon(
                        demo ? Icons.science_outlined : Icons.cloud_off_outlined,
                        size: 16,
                        color: demo ? scheme.onSecondaryContainer : scheme.onErrorContainer,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          message,
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                color: demo ? scheme.onSecondaryContainer : scheme.onErrorContainer,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: child,
              ),
            ),
          ],
        );
      },
    );
  }
}
