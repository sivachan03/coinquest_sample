import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// ─── Auth ───
import '../../features/auth/presentation/screens/welcome_screen.dart';
import '../../features/auth/presentation/screens/signup_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';

// ─── 13-15 Junior (Gamified) ───
import '../../features/gamification/presentation/screens/dashboard_screen.dart';
import '../../features/learn/presentation/screens/learn_earn_screen.dart';
import '../../features/community/presentation/screens/community_screen.dart';
import '../../features/goal/presentation/screens/savings_goals_screen.dart';

// ─── 16-18 Senior (Pro) ───
import '../../features/budgeting/presentation/widgets/pro_dashboard_screen.dart';
import '../../features/learn/presentation/screens/learn_pro_screen.dart';
import '../../features/insights/presentation/screens/insights_screen.dart';
import '../../features/budgeting/presentation/screens/spending_analytics_screen.dart';
import '../../features/budgeting/presentation/screens/savings_vaults_screen.dart';

// ─── Shared ───
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/parent/presentation/screens/parent_approval_screen.dart';

class AppRoutes {
  AppRoutes._();

  // Global
  static const splash = '/';
  static const welcome = '/welcome';
  static const signup = '/signup';
  static const login = '/login';
  static const parentApproval = '/parent-approval';

  // 13-15 Junior
  static const home = '/home';
  static const learn = '/learn';
  static const community = '/community';
  static const goals = '/goals';

  // 16-18 Senior
  static const proHome = '/home/pro';
  static const learnPro = '/learn-pro';
  static const insights = '/insights';
  static const analytics = '/analytics';
  static const savingsVaults = '/savings-vaults';

  // Shared
  static const profile = '/profile';
}

final appRouter = GoRouter(
  initialLocation: AppRoutes.splash,
  routes: [
    // ─── Global ───
    GoRoute(path: AppRoutes.splash, builder: (_, __) => const SplashScreen()),
    GoRoute(path: AppRoutes.welcome, builder: (_, __) => const WelcomeScreen()),
    GoRoute(path: AppRoutes.signup, builder: (_, __) => const SignupScreen()),
    GoRoute(
      path: AppRoutes.login,
      builder: (_, state) {
        final startWithPin = state.uri.queryParameters['pin'] == 'true';
        return LoginScreen(startWithPin: startWithPin); 
      },
    ),
    GoRoute(
      path: AppRoutes.parentApproval,
      builder: (_, __) => const ParentApprovalScreen(),
    ),

    // ─── 13-15 Junior ───
    GoRoute(path: AppRoutes.home, builder: (_, __) => const DashboardScreen()),
    GoRoute(path: AppRoutes.learn, builder: (_, __) => const LearnEarnScreen()),
    GoRoute(
      path: AppRoutes.community,
      builder: (_, __) => const CommunityScreen(),
    ),
    GoRoute(
      path: AppRoutes.goals,
      builder: (_, __) => const SavingsGoalsScreen(),
    ),

    // ─── 16-18 Senior ───
    GoRoute(
      path: AppRoutes.proHome,
      builder: (_, __) => const ProDashboardScreen(),
    ),
    GoRoute(
      path: AppRoutes.learnPro,
      builder: (_, __) => const LearnProScreen(),
    ),
    GoRoute(
      path: AppRoutes.insights,
      builder: (_, __) => const InsightsScreen(),
    ),
    GoRoute(
      path: AppRoutes.analytics,
      builder: (_, __) => const SpendingAnalyticsScreen(),
    ),
    GoRoute(
      path: AppRoutes.savingsVaults,
      builder: (_, __) => const SavingsVaultsScreen(),
    ),

    // ─── Shared ───
    GoRoute(path: AppRoutes.profile, builder: (_, __) => const ProfileScreen()),
  ],
);
