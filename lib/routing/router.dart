import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../data/providers.dart';
import '../ui/features/auth/views/login_screen.dart';
import '../ui/features/auth/views/register_screen.dart';
import '../ui/features/onboarding/views/onboarding_screen.dart';
import '../ui/features/shell/main_shell.dart';
import '../ui/features/home/views/home_screen.dart';
import '../ui/features/discover/views/discover_screen.dart';
import '../ui/features/my_stuff/views/my_stuff_screen.dart';
import '../ui/features/profile/views/profile_screen.dart';
import '../ui/features/task/views/create_task_screen.dart';
import '../ui/features/task/views/task_detail_screen.dart';
import '../ui/features/notifications/views/notifications_screen.dart';
import '../ui/features/streak/views/streak_screen.dart';
import '../ui/features/settings/views/settings_screen.dart';
import '../ui/features/feed/views/event_detail_screen.dart';
import '../ui/features/friends/views/friend_requests_screen.dart';
import '../ui/features/friends/views/search_users_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/home',
    redirect: (context, state) {
      final isLoggedIn = authState.isLoggedIn;
      final isOnboarded = authState.isOnboarded;
      final isAuthRoute = state.matchedLocation == '/login' ||
          state.matchedLocation == '/register';
      final isOnboardingRoute = state.matchedLocation == '/onboarding';

      if (!isLoggedIn && !isAuthRoute) return '/login';
      if (isLoggedIn && !isOnboarded && !isOnboardingRoute) return '/onboarding';
      if (isLoggedIn && isOnboarded && isAuthRoute) return '/home';
      if (isLoggedIn && isOnboarded && isOnboardingRoute) return '/home';
      return null;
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
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: HomeScreen(),
            ),
          ),
          GoRoute(
            path: '/discover',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: DiscoverScreen(),
            ),
          ),
          GoRoute(
            path: '/my-stuff',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: MyStuffScreen(),
            ),
          ),
          GoRoute(
            path: '/profile',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ProfileScreen(),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/task/create',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const CreateTaskScreen(),
      ),
      GoRoute(
        path: '/task/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final taskId = state.pathParameters['id']!;
          return TaskDetailScreen(taskId: taskId);
        },
      ),
      GoRoute(
        path: '/notifications',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/streak',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const StreakScreen(),
      ),
      GoRoute(
        path: '/settings',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/event/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final eventId = state.pathParameters['id']!;
          return EventDetailScreen(eventId: eventId);
        },
      ),
      GoRoute(
        path: '/friends/requests',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const FriendRequestsScreen(),
      ),
      GoRoute(
        path: '/friends/search',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SearchUsersScreen(),
      ),
    ],
  );
});
