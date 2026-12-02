import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/notifications/firebase_notification_service.dart';
import 'core/supabase/supabase_service.dart';
import 'deutschawy_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final localeCode = prefs.getString('language_code') ?? 'ar';

  await SupabaseService.instance.initialize();
  await FirebaseNotificationService.instance.ensureFirebaseCore();
  if (!kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS) &&
      FirebaseNotificationService.instance.isFirebaseReady) {
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  }

  runApp(DeutschawyApp(prefs: prefs));

  unawaited(
    FirebaseNotificationService.instance.initialize(localeCode: localeCode),
  );
}
