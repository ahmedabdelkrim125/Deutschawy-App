import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as timezone_data;
import 'package:timezone/timezone.dart' as timezone;

import '../models/vocab_entry.dart';

class StudyReminderService {
  StudyReminderService._();

  static final StudyReminderService instance = StudyReminderService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  Future<void>? _initializing;

  Future<void> initialize() => _initializing ??= _initialize();

  Future<void> _initialize() async {
    timezone_data.initializeTimeZones();
    final local = await FlutterTimezone.getLocalTimezone();
    timezone.setLocalLocation(timezone.getLocation(local.identifier));

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
    );
  }

  Future<bool> schedule(
    VocabEntry entry, {
    required String localeCode,
    bool requestPermission = true,
  }) async {
    await initialize();
    if (entry.reminderEveryDays <= 0 || entry.nextReminderAt == null) {
      await cancel(entry.id);
      return true;
    }

    final permitted = await _requestPermission(prompt: requestPermission);
    if (!permitted) return false;

    final due = timezone.TZDateTime.from(entry.nextReminderAt!, timezone.local);
    final daily = entry.reminderEveryDays == 1;
    final weekly = entry.reminderEveryDays == 7;
    await _plugin.zonedSchedule(
      id: _notificationId(entry.id),
      title: _title(localeCode),
      body: _body(entry, localeCode),
      scheduledDate: due,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'vocabulary_review',
          'Vocabulary review',
          channelDescription: 'Reminders to review saved German words.',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          color: Color(0xFFD93829),
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: entry.id,
      matchDateTimeComponents: daily
          ? DateTimeComponents.time
          : weekly
          ? DateTimeComponents.dayOfWeekAndTime
          : null,
    );
    return true;
  }

  Future<void> cancel(String entryId) async {
    await initialize();
    await _plugin.cancel(id: _notificationId(entryId));
  }

  Future<bool> _requestPermission({required bool prompt}) async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final result = prompt
          ? await android?.requestNotificationsPermission()
          : await android?.areNotificationsEnabled();
      return result ?? false;
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      final result = prompt
          ? await ios?.requestPermissions(alert: true, badge: true, sound: true)
          : (await ios?.checkPermissions())?.isEnabled;
      return result ?? false;
    }
    return true;
  }

  int _notificationId(String value) {
    var hash = 0x811c9dc5;
    for (final byte in value.codeUnits) {
      hash = ((hash ^ byte) * 0x01000193) & 0x7fffffff;
    }
    return hash;
  }

  String _title(String localeCode) => switch (localeCode) {
    'ar' => 'وقت مراجعة كلماتك',
    'de' => 'Zeit für deine Wiederholung',
    _ => 'Time to review your words',
  };

  String _body(VocabEntry entry, String localeCode) => switch (localeCode) {
    'ar' => 'راجع: ${entry.text}',
    'de' => 'Wiederhole: ${entry.text}',
    _ => 'Review: ${entry.text}',
  };
}
