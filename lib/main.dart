import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app.dart';
import 'data/models/daily_note.dart';
import 'data/models/daily_summary.dart';
import 'data/models/subscription_status.dart';
import 'data/models/user_settings.dart';
import 'data/models/wear_session.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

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
