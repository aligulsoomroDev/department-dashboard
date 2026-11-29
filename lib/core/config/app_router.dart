import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/data/auth_repository.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/auth/presentation/otp_verification_screen.dart';
import '../../features/auth/presentation/user_management_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/resources/presentation/resources_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/announcements/presentation/announcements_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authControllerProvider);
  final authRepo = ref.watch(authRepositoryProvider);
  final isLoggedIn = authRepo.currentUser != null && authState.profile != null;
  final role = authState.profile?.role ?? 'student';

  return GoRouter(
    initialLocation: isLoggedIn ? '/dashboard' : '/login',
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/verify-otp',
        builder: (context, state) {
          final email = state.uri.queryParameters['email'] ?? '';
          return OtpVerificationScreen(email: email);
        },
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/resources',
        builder: (context, state) => const ResourcesScreen(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/announcements',
        builder: (context, state) => const AnnouncementsScreen(),
      ),
      GoRoute(
        path: '/user-management',
        builder: (context, state) => const UserManagementScreen(),
      ),
    ],
    redirect: (context, state) {
      const publicRoutes = [
        '/login',
        '/register',
        '/forgot-password',
        '/verify-otp',
      ];
      final isPublicRoute = publicRoutes.contains(state.matchedLocation);

      if (!isLoggedIn && !isPublicRoute) {
        return '/login';
      }

      if (isLoggedIn && isPublicRoute) {
        return '/dashboard';
      }

      if (isLoggedIn && state.matchedLocation == '/user-management' && role != 'chairperson') {
        return '/dashboard';
      }

      return null;
    },
  );
});
