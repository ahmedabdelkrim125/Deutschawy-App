import 'dart:convert';
import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as timezone_data;
import 'package:timezone/timezone.dart' as timezone;

import '../../../../core/notifications/app_notification_item.dart';
import '../../../../core/notifications/firebase_notification_service.dart';
import '../../../../core/supabase/supabase_service.dart';

enum CourseReminderFrequency { daily, every2Days, weekly, customMinutes }

class CourseReminderConfig {
  const CourseReminderConfig({
    required this.courseId,
    required this.courseTitle,
    required this.enabled,
    this.hour = 20,
    this.minute = 0,
    this.frequency = CourseReminderFrequency.daily,
    this.intervalMinutes = 60,
  });

  final String courseId;
  final String courseTitle;
  final bool enabled;
  final int hour;
  final int minute;
  final CourseReminderFrequency frequency;
  final int intervalMinutes;

  Map<String, dynamic> toJson() => {
    'courseId': courseId,
    'courseTitle': courseTitle,
    'enabled': enabled,
    'hour': hour,
    'minute': minute,
    'frequency': frequency.name,
    'intervalMinutes': intervalMinutes,
  };

  factory CourseReminderConfig.fromJson(Map<String, dynamic> json) {
    final freqName = json['frequency'] as String? ?? 'daily';
    final frequency = CourseReminderFrequency.values.firstWhere(
      (value) => value.name == freqName,
      orElse: () => CourseReminderFrequency.daily,
    );
    return CourseReminderConfig(
      courseId: json['courseId'] as String? ?? '',
      courseTitle: json['courseTitle'] as String? ?? '',
      enabled: json['enabled'] as bool? ?? false,
      hour: (json['hour'] as num?)?.toInt() ?? 20,
      minute: (json['minute'] as num?)?.toInt() ?? 0,
      frequency: frequency,
      intervalMinutes: (json['intervalMinutes'] as num?)?.toInt() ?? 60,
    );
  }
}

class CourseReminderService {
  CourseReminderService._();

  static final CourseReminderService instance = CourseReminderService._();

  static const String _storageKey = 'course_reminders_v1';
  static const String _channelId = 'deutschawy_course_study';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  Future<void>? _initializing;

  String get _scopedKey =>
      SupabaseService.instance.scopedStorageKey(_storageKey);

  Future<void> initialize() => _initializing ??= _initialize();

  Future<void> _initialize() async {
    try {
      timezone_data.initializeTimeZones();
      final local = await FlutterTimezone.getLocalTimezone();
      timezone.setLocalLocation(timezone.getLocation(local.identifier));
    } catch (_) {}

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
    );
  }

  Future<Map<String, CourseReminderConfig>> loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_scopedKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final map = <String, CourseReminderConfig>{};
      for (final entry in decoded.entries) {
        if (entry.value is Map) {
          final cfg = CourseReminderConfig.fromJson(
            Map<String, dynamic>.from(entry.value as Map),
          );
          if (cfg.courseId.isNotEmpty) {
            map[entry.key] = cfg;
          }
        }
      }
      return map;
    } catch (_) {
      return {};
    }
  }

  Future<CourseReminderConfig?> getForCourse(String courseId) async {
    final all = await loadAll();
    return all[courseId];
  }

  Future<void> _saveAll(Map<String, CourseReminderConfig> all) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _scopedKey,
      jsonEncode({
        for (final entry in all.entries) entry.key: entry.value.toJson(),
      }),
    );
  }

  Future<bool> saveAndSchedule(
    CourseReminderConfig config, {
    required String localeCode,
    bool requestPermission = true,
  }) async {
    await initialize();
    final all = await loadAll();
    all[config.courseId] = config;
    await _saveAll(all);

    if (!config.enabled) {
      await _plugin.cancel(id: _notificationId(config.courseId));
      return true;
    }

    final permitted = await _requestPermission(prompt: requestPermission);
    if (!permitted) return false;

    await _schedulePlugin(config, localeCode: localeCode);
    return true;
  }

  Future<void> removeCourseReminder(String courseId) async {
    await initialize();
    final all = await loadAll();
    if (all.remove(courseId) != null) {
      await _saveAll(all);
    }
    await _plugin.cancel(id: _notificationId(courseId));
  }

  Future<void> rescheduleActive({required String localeCode}) async {
    final all = await loadAll();
    final active = all.values.where((c) => c.enabled).toList();
    if (active.isEmpty) return;
    await initialize();
    final permitted = await _requestPermission(prompt: false);
    if (!permitted) return;
    for (final config in active) {
      try {
        await _schedulePlugin(config, localeCode: localeCode);
      } catch (_) {}
    }
  }

  Future<void> sendNow({
    required String courseId,
    required String courseTitle,
    required String localeCode,
  }) async {
    await initialize();
    await _requestPermission(prompt: true);
    final title = _title(courseTitle, localeCode);
    final body = _body(courseTitle, localeCode);
    final id = _notificationId('now_$courseId');
    try {
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: _details(),
        payload: 'course:$courseId',
      );
    } catch (error) {
      debugPrint('Course immediate notification skipped: $error');
    }

    await FirebaseNotificationService.instance.addLocalInboxNotification(
      AppNotificationItem(
        id: 'course_${courseId}_${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        body: body,
        receivedAt: DateTime.now(),
        source: 'course',
        route: '/courses/$courseId',
      ),
    );
  }

  Future<void> _schedulePlugin(
    CourseReminderConfig config, {
    required String localeCode,
  }) async {
    final id = _notificationId(config.courseId);
    final title = _title(config.courseTitle, localeCode);
    final body = _body(config.courseTitle, localeCode);
    final details = _details();

    if (config.frequency == CourseReminderFrequency.customMinutes) {
      final mins = config.intervalMinutes.clamp(1, 525600);
      await _plugin.periodicallyShowWithDuration(
        id: id,
        title: title,
        body: body,
        repeatDurationInterval: Duration(minutes: mins),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: 'course:${config.courseId}',
      );
      return;
    }

    if (config.frequency == CourseReminderFrequency.every2Days) {
      await _plugin.periodicallyShowWithDuration(
        id: id,
        title: title,
        body: body,
        repeatDurationInterval: const Duration(days: 2),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: 'course:${config.courseId}',
      );
      return;
    }

    final now = timezone.TZDateTime.now(timezone.local);
    var scheduled = timezone.TZDateTime(
      timezone.local,
      now.year,
      now.month,
      now.day,
      config.hour,
      config.minute,
    );
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduled,
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: 'course:${config.courseId}',
      matchDateTimeComponents:
          config.frequency == CourseReminderFrequency.weekly
          ? DateTimeComponents.dayOfWeekAndTime
          : DateTimeComponents.time,
    );
  }

  NotificationDetails _details() => const NotificationDetails(
    android: AndroidNotificationDetails(
      _channelId,
      'Course Study Reminders',
      channelDescription: 'Scheduled reminders for your German courses.',
      importance: Importance.high,
      priority: Priority.high,
      color: Color(0xFFD93829),
    ),
    iOS: DarwinNotificationDetails(),
  );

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
    for (final byte in 'course_$value'.codeUnits) {
      hash = ((hash ^ byte) * 0x01000193) & 0x7fffffff;
    }
    return hash;
  }

  String _title(String courseTitle, String localeCode) => switch (localeCode) {
    'ar' => 'ميعاد مذاكرة: $courseTitle',
    'de' => 'Lernzeit: $courseTitle',
    _ => 'Study time: $courseTitle',
  };

  String _body(String courseTitle, String localeCode) => switch (localeCode) {
    'ar' => 'افتح Deutschawy وكمل درس جديد وحافظ على الاستريك بتاعك 🔥',
    'de' => 'Öffne Deutschawy und mach mit deiner Lektion weiter 🔥',
    _ => 'Open Deutschawy, continue your lesson, and keep your streak alive 🔥',
  };
}
