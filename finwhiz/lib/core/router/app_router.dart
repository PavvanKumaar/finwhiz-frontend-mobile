import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/register_screen.dart';
import '../../features/auth/presentation/signup_page.dart';
import '../../features/auth/providers/signup_provider.dart';
import '../../features/home/main_layout.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/transactions/all_transactions_screen.dart';

import '../../features/tracker/tracker_screen.dart';
import '../../features/tracker/emi_payment_screen.dart';
import '../../features/tracker/emergency_fund_screen.dart';
import '../../features/tracker/add_asset_screen.dart';
import '../../features/tracker/add_emergency_fund_screen.dart';
import '../../features/tracker/add_emi_screen.dart';
import '../auth/auth_state.dart';
import '../providers/auth_provider.dart';
import '../widgets/loading_screen.dart';

class AppRouter {
  static String? intendedLocation;

  /// Built once in main() after [AuthProvider] exists, so the router can
  /// gate routes behind auth state and re-evaluate whenever it changes.
  static GoRouter build(AuthProvider authProvider) {
    return GoRouter(
    initialLocation: '/login',
    refreshListenable: authProvider,
    redirect: (context, state) {
      final location = state.matchedLocation;
      final authState = authProvider.state;

      final isInitializing = authState is AuthInitial || authState is AuthValidating;
      final isPublicRoute = location == '/login' ||
          location == '/register' ||
          location == '/signup';

      if (isInitializing) {
        if (location != '/loading') {
          intendedLocation = state.uri.toString();
          return '/loading';
        }
        return null;
      }

      if (location == '/loading') {
        if (authState is AuthAuthenticated) {
          final target = intendedLocation;
          intendedLocation = null;
          if (target != null && target != '/loading' && target != '/login' && target != '/register' && target != '/signup') {
            return target;
          }
          return '/home';
        }
        final target = intendedLocation;
        intendedLocation = null;
        if (target != null && target != '/loading' && target != '/login' && target != '/register' && target != '/signup') {
          return '/login?returnTo=${Uri.encodeComponent(target)}';
        }
        return '/login';
      }

      if (authState is AuthRefreshing || authState is AuthLoggingIn) {
        return null;
      }

      if (authState is AuthAuthenticated) {
        return isPublicRoute ? '/home' : null;
      }

      if (!isPublicRoute) {
        return '/login?returnTo=${Uri.encodeComponent(state.uri.toString())}';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/loading',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const LoadingScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      // §4.1  New 4-step signup wizard — wrapped in its own SignupProvider
      //        so state is isolated to the signup flow and disposed on exit.
      GoRoute(
        path: '/signup',
        builder: (context, state) => ChangeNotifierProvider(
          create: (_) => SignupProvider(),
          child: const SignupPage(),
        ),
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
