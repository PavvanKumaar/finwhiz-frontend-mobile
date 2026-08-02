import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/register_screen.dart';
import '../../features/auth/presentation/forgot_password_page.dart';
import '../../features/auth/presentation/security_questions_setup_page.dart';
import '../../features/auth/presentation/signup_page.dart';
import '../../features/auth/providers/forgot_password_provider.dart';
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

  /// "Skip for now" on the security-questions setup prompt sets this so it
  /// doesn't re-nag for the rest of this app session — resets on a fresh
  /// launch, so a user who keeps skipping is asked again next time they open
  /// the app, until they actually configure questions (at which point
  /// currentUser.securityQuestionsSet becomes true and this stops mattering).
  static bool securityQuestionsPromptDismissedThisSession = false;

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
      // /signup?resumeProfile=true is reached by an *already-authenticated*
      // new Google user (from the login screen's button) to fill in Profile
      // Details — it must not be treated as a pre-auth route or the
      // AuthAuthenticated branch below would bounce it straight to /home.
      final isSignupResumeProfile =
          location == '/signup' && state.uri.queryParameters['resumeProfile'] == 'true';
      final isPublicRoute = location == '/login' ||
          location == '/register' ||
          location == '/forgot-password' ||
          (location == '/signup' && !isSignupResumeProfile);

      if (isInitializing) {
        if (location != '/loading') {
          intendedLocation = state.uri.toString();
          return '/loading';
        }
        return null;
      }

      if (location == '/loading') {
        // Compare on the path only — a target like '/signup?resumeProfile=true'
        // must still match '/signup' here, or it survives past this guard as
        // if it were some arbitrary deep link and bounces the (already
        // authenticated) resume-profile flow back into '/signup' in a loop
        // instead of falling through to '/home'.
        final targetPath = intendedLocation == null ? null : Uri.parse(intendedLocation!).path;
        final isTargetExcluded = targetPath == null ||
            targetPath == '/loading' ||
            targetPath == '/login' ||
            targetPath == '/register' ||
            targetPath == '/signup';

        if (authState is AuthAuthenticated) {
          final target = intendedLocation;
          intendedLocation = null;
          if (!isTargetExcluded) {
            return target;
          }
          return '/home';
        }
        final target = intendedLocation;
        intendedLocation = null;
        if (!isTargetExcluded) {
          return '/login?returnTo=${Uri.encodeComponent(target!)}';
        }
        return '/login';
      }

      if (authState is AuthRefreshing || authState is AuthLoggingIn) {
        return null;
      }

      if (authState is AuthAuthenticated) {
        // One-time (per app session) nudge for existing accounts without
        // security questions configured — takes priority over any other
        // destination until configured or skipped.
        final needsSecurityQuestionsPrompt =
            authProvider.currentUser?.securityQuestionsSet == false &&
            !AppRouter.securityQuestionsPromptDismissedThisSession &&
            location != '/security-questions-setup';
        if (needsSecurityQuestionsPrompt) {
          return '/security-questions-setup';
        }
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
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => ChangeNotifierProvider(
          create: (_) => ForgotPasswordProvider(),
          child: const ForgotPasswordPage(),
        ),
      ),
      GoRoute(
        path: '/security-questions-setup',
        builder: (context, state) => const SecurityQuestionsSetupPage(),
      ),
      // §4.1  New 4-step signup wizard — wrapped in its own SignupProvider
      //        so state is isolated to the signup flow and disposed on exit.
      GoRoute(
        path: '/signup',
        builder: (context, state) {
          final resumeProfile = state.uri.queryParameters['resumeProfile'] == 'true';
          return ChangeNotifierProvider(
            create: (context) {
              final provider = SignupProvider();
              // A new account created via the login screen's Google button
              // (see google_login_button.dart) already completed the backend
              // exchange + login — just seed the wizard at Profile Details.
              if (resumeProfile) {
                final user = context.read<AuthProvider>().currentUser;
                if (user != null) provider.resumeAtProfileStep(user: user);
              }
              return provider;
            },
            child: const SignupPage(),
          );
        },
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
