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
    if (entry.reminderEveryMinutes <= 0 || entry.nextReminderAt == null) {
      await cancel(entry.id);
      return true;
    }

    final permitted = await _requestPermission(prompt: requestPermission);
    if (!permitted) return false;

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'vocabulary_review',
        'Vocabulary review',
        channelDescription: 'Reminders to review saved German words.',
        importance: Importance.high,
        priority: Priority.high,
        color: Color(0xFFD93829),
      ),
      iOS: DarwinNotificationDetails(),
    );

    final id = _notificationId(entry.id);
    final title = _title(localeCode);
    final body = _body(entry, localeCode);
    final minutes = entry.reminderEveryMinutes;

    // Daily (1440m) and Weekly (10080m) can leverage calendar-aligned schedules;
    // any custom minute/hour/multi-day interval uses periodicallyShowWithDuration.
    if (minutes == 1440 || minutes == 10080) {
      final due = timezone.TZDateTime.from(
        entry.nextReminderAt!,
        timezone.local,
      );
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: due,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: entry.id,
        matchDateTimeComponents: minutes == 1440
            ? DateTimeComponents.time
            : DateTimeComponents.dayOfWeekAndTime,
      );
      return true;
    }

    await _plugin.periodicallyShowWithDuration(
      id: id,
      title: title,
      body: body,
      repeatDurationInterval: Duration(minutes: minutes.clamp(1, 525600)),
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: entry.id,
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
