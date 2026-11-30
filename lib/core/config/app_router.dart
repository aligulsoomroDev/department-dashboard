import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/data/auth_repository.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/auth/presentation/onboarding_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/auth/presentation/otp_verification_screen.dart';
import '../../features/auth/presentation/user_management_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/profiles/presentation/profile_screen.dart';
import '../../features/resources/presentation/resources_screen.dart';
import '../../features/community/presentation/community_feed_screen.dart';
import '../../features/mentorship/presentation/mentorship_screen.dart';
import '../../features/projects/presentation/projects_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/announcements/presentation/announcements_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authRepo = ref.watch(authRepositoryProvider);
  final routerNotifier = RouterNotifier(ref);
  final initialAuthState = ref.read(authControllerProvider);
  final initialLoggedIn = authRepo.currentUser != null && initialAuthState.profile != null;

  return GoRouter(
    initialLocation: initialLoggedIn ? '/dashboard' : '/onboarding',
    refreshListenable: routerNotifier,
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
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
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/community',
        builder: (context, state) => const CommunityFeedScreen(),
      ),
      GoRoute(
        path: '/mentorship',
        builder: (context, state) => const MentorshipScreen(),
      ),
      GoRoute(
        path: '/projects',
        builder: (context, state) => const ProjectsScreen(),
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
      final authState = ref.read(authControllerProvider);
      final isLoggedIn = authRepo.currentUser != null && authState.profile != null;
      final role = authState.profile?.role ?? 'student';

      const publicRoutes = [
        '/onboarding',
        '/login',
        '/register',
        '/forgot-password',
      ];
      final isPublicRoute = publicRoutes.contains(state.matchedLocation);

      if (!isLoggedIn && !isPublicRoute) {
        return '/onboarding';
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

class RouterNotifier extends ChangeNotifier {
  final Ref _ref;

  RouterNotifier(this._ref) {
    _ref.listen(authControllerProvider, (_, __) => notifyListeners());
  }
}
