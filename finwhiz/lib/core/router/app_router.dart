import 'package:go_router/go_router.dart';
import '../../features/auth/login_screen.dart';
import '../../features/home/main_layout.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/transactions/all_transactions_screen.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: '/login',
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const MainLayout(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/transactions',
        builder: (context, state) => const AllTransactionsScreen(),
      ),
    ],
  );
}
