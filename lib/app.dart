import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/local_storage_repository.dart';

class AlignerTimerApp extends ConsumerWidget {
  const AlignerTimerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Repository'nin initialized olduğundan emin ol
    final localStorage = ref.watch(localStorageRepositoryProvider);
    
    return FutureBuilder(
      future: localStorage.init(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            home: const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            ),
          );
        }
        
        if (snapshot.hasError) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              body: Center(
                child: Text('Hata: ${snapshot.error}'),
              ),
            ),
          );
        }
        
        return const _AppContent();
      },
    );
  }
}

class _AppContent extends ConsumerWidget {
  const _AppContent();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Aligner Timer',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: router,
    );
  }
}
