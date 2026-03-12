import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/repositories/local_storage_repository.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/history/screens/history_screen.dart';
import '../../features/onboarding/screens/onboarding_screen.dart';
import '../../features/premium/screens/premium_screen.dart';
import '../../features/settings/screens/settings_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final localStorage = ref.watch(localStorageRepositoryProvider);
  
  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) async {
      try {
        final isOnboardingCompleted = await localStorage.isOnboardingCompleted();
        final isOnboardingRoute = state.matchedLocation == '/onboarding';
        
        if (!isOnboardingCompleted && !isOnboardingRoute) {
          return '/onboarding';
        }
        
        if (isOnboardingCompleted && isOnboardingRoute) {
          return '/';
        }
      } catch (e) {
        debugPrint('Router redirect error: $e');
      }
      
      return null;
    },
    errorBuilder: (context, state) {
      return Scaffold(
        body: Center(
          child: Text('Sayfa bulunamadı: ${state.matchedLocation}'),
        ),
      );
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/history',
        builder: (context, state) => const HistoryScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/premium',
        builder: (context, state) => const PremiumScreen(),
      ),
    ],
  );
});
