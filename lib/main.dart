import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app.dart';
import 'core/theme/app_colors.dart';
import 'data/models/daily_note.dart';
import 'data/models/daily_summary.dart';
import 'data/models/subscription_status.dart';
import 'data/models/user_settings.dart';
import 'data/models/wear_session.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Accessibility'i web için etkinleştir
  if (kIsWeb) {
    SemanticsBinding.instance.ensureSemantics();
  }

  // Sistem çubuklarının stillerini ayarla (hemen başta)
  await _setSystemUIOverlayStyle();

  // Hive başlatma
  await Hive.initFlutter();

  // Adapter'ları kaydet
  Hive.registerAdapter(UserSettingsAdapter());
  Hive.registerAdapter(WearSessionAdapter());
  Hive.registerAdapter(DailySummaryAdapter());
  Hive.registerAdapter(DailyNoteAdapter());
  Hive.registerAdapter(SubscriptionStatusAdapter());

  // Bildirim servisini başlat
  final notificationService = NotificationService();
  await notificationService.init();

  runApp(
    const ProviderScope(
      child: AlignerTimerApp(),
    ),
  );
}

/// Sistem çubuklarının (status bar ve navigation bar) stillerini ayarlar
/// 
/// flutter-theming skill'ine göre:
/// - Status bar ve navigation bar uygulama temasına uyumlu olmalı
/// - Açık tema için koyu iconlar (Brightness.dark)
/// - Navigation bar arka planı uygulama renginde olmalı
Future<void> _setSystemUIOverlayStyle() async {
  // Açık tema renkleri (varsayılan)
  const backgroundColor = AppColors.surfaceContainerLow; // #F8FAFC
  
  const systemOverlayStyle = SystemUiOverlayStyle(
    // Status bar
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    // Navigation bar (Android) - UYGULAMA RENGİNDE
    systemNavigationBarColor: backgroundColor,
    systemNavigationBarIconBrightness: Brightness.dark,
    systemNavigationBarDividerColor: backgroundColor,
  );

  // Edge-to-edge modunu etkinleştir
  // Bu sayede navigation bar ve status bar içerikle aynı renk olur
  if (Platform.isAndroid) {
    await SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.edgeToEdge,
    );
  }

  // Overlay stilini uygula
  SystemChrome.setSystemUIOverlayStyle(systemOverlayStyle);
}
