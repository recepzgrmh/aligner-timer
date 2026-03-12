import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

/// Root uygulama widget'ı
/// 
/// Material 3 tasarım sistemi kullanılarak oluşturulmuştur.
/// Edge-to-edge tasarım ile sistem çubukları arka plan rengine sahiptir.
class AlignerTimerApp extends ConsumerWidget {
  const AlignerTimerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Aligner Timer',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: router,
      builder: (context, child) {
        // Her sayfa değişiminde sistem çubuklarını yeniden ayarla
        // AnnotatedRegion ile tüm sayfa için sistem çubuk stili belirle
        final brightness = Theme.of(context).brightness;
        final isDark = brightness == Brightness.dark;
        
        // Arka plan rengini temaya göre belirle
        final backgroundColor = isDark 
            ? const Color(0xFF0F172A)  // Dark theme surfaceContainerLow
            : const Color(0xFFF8FAFC); // Light theme surfaceContainerLow
        
        // Sistem çubukları için stil
        final systemUiOverlayStyle = SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          statusBarBrightness: brightness,
          // Navigation bar için ARKA PLAN RENGİ
          systemNavigationBarColor: backgroundColor,
          systemNavigationBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          systemNavigationBarDividerColor: backgroundColor,
        );
        
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: systemUiOverlayStyle,
          sized: false,
          child: Container(
            // Container ile arka plan rengini zorla
            color: backgroundColor,
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
    );
  }
}
