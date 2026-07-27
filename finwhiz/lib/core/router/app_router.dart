import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/register_screen.dart';
import '../../features/home/main_layout.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/transactions/all_transactions_screen.dart';

import '../../features/tracker/tracker_screen.dart';
import '../../features/tracker/emi_payment_screen.dart';
import '../../features/tracker/emergency_fund_screen.dart';
import '../../features/tracker/add_asset_screen.dart';
import '../../features/tracker/add_emergency_fund_screen.dart';
import '../../features/tracker/add_emi_screen.dart';
import '../providers/auth_provider.dart';

class AppRouter {
  /// Built once in main() after [AuthProvider] exists, so the router can
  /// gate routes behind auth state and re-evaluate whenever it changes.
  static GoRouter build(AuthProvider authProvider) {
    return GoRouter(
    initialLocation: '/login',
    refreshListenable: authProvider,
    redirect: (context, state) {
      final loggingIn = state.matchedLocation == '/login' ||
          state.matchedLocation == '/register';

      switch (authProvider.status) {
        case AuthStatus.unknown:
          return null;
        case AuthStatus.unauthenticated:
        case AuthStatus.requires2FA:
          return loggingIn ? null : '/login';
        case AuthStatus.authenticated:
          return loggingIn ? '/home' : null;
      }
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const MainLayout(),
      ),
      GoRoute(
        path: '/profile',
        pageBuilder: (context, state) {
          return CustomTransitionPage(
            key: state.pageKey,
            child: const ProfileScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.1),
                    end: Offset.zero,
                  ).animate(CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  )),
                  child: child,
                ),
              );
            },
          );
        },
      ),
      GoRoute(
        path: '/transactions',
        builder: (context, state) => const AllTransactionsScreen(),
      ),
      GoRoute(
        path: '/tracker',
        builder: (context, state) => const TrackerScreen(),
      ),

      GoRoute(
        path: '/emi-payment',
        builder: (context, state) => const EmiPaymentScreen(),
      ),

      GoRoute(
        path: '/emergency-fund',
        builder: (context, state) => const EmergencyFundScreen(),
      ),

      GoRoute(
        path: '/add-asset',
        builder: (context, state) => const AddAssetScreen(),
      ),

      GoRoute(
        path: '/add-emergency-fund',
        builder: (context, state) =>
        const AddEmergencyFundScreen(),
      ),
      GoRoute(
        path: '/add-emi',
        builder: (context, state) =>
        const AddEmiScreen(),
      ),
    ],
    );
  }
}
