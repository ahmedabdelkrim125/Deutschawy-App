import 'dart:async';
import 'dart:convert';
import 'dart:ui' show Color;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as timezone_data;
import 'package:timezone/timezone.dart' as timezone;

import '../../firebase_options.dart';
import '../supabase/supabase_service.dart';
import 'app_notification_item.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  } catch (_) {}

  await FirebaseNotificationService.persistRemoteMessage(message);
}

class FirebaseNotificationService {
  FirebaseNotificationService._();

  static final FirebaseNotificationService instance =
      FirebaseNotificationService._();

  static const _inboxKey = 'firebase_notification_inbox_v1';
  static const _deviceIdKey = 'firebase_device_id_v1';
  static const _pushEnabledKey = 'firebase_push_enabled_v1';
  static const _dailyReminderKey = 'daily_study_reminder_enabled_v1';
  static const _dailyHourKey = 'daily_study_reminder_hour_v1';
  static const _dailyMinuteKey = 'daily_study_reminder_minute_v1';
  static const _subscribedLocaleKey = 'firebase_subscribed_locale_v1';

  static const _pushChannelId = 'deutschawy_push';
  static const _dailyReminderId = 900100;

  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();
  final StreamController<List<AppNotificationItem>> _inboxController =
      StreamController<List<AppNotificationItem>>.broadcast();

  StreamSubscription<RemoteMessage>? _onMessageSub;
  StreamSubscription<RemoteMessage>? _onOpenSub;
  StreamSubscription<String>? _registeredSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _announcementsSub;

  bool _initialized = false;
  bool _firebaseReady = false;
  bool _firestoreAvailable = true;
  bool _localReady = false;
  String? _fcmToken;
  String _currentLocale = 'ar';
  List<AppNotificationItem> _cachedInbox = const [];

  bool get isFirebaseReady => _firebaseReady;
  String? get fcmToken => _fcmToken;
  List<AppNotificationItem> get currentInbox => _cachedInbox;
  Stream<List<AppNotificationItem>> get inboxStream => _inboxController.stream;

  /// Fast, non-blocking local Firebase Core bootstrap safe to call before `runApp`.
  Future<void> ensureFirebaseCore() async {
    if (_firebaseReady) return;
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      return;
    }
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        ).timeout(const Duration(seconds: 4));
      }
      FirebaseFirestore.instance.settings = const Settings(
        persistenceEnabled: true,
        cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
      );
      _firebaseReady = true;
    } catch (error) {
      debugPrint('Firebase Core init skipped (offline mode): $error');
      _firebaseReady = false;
    }
  }

  Future<void> initialize({String localeCode = 'ar'}) async {
    _currentLocale = localeCode;
    await _loadInboxFromDisk();
    await _initLocalPlugin();

    if (_initialized) return;
    _initialized = true;

    await ensureFirebaseCore();
    if (_firebaseReady) {
      await _initMessagingAndSync();
    }
    unawaited(syncAnnouncementsFromSupabase());
  }

  Future<void> _initLocalPlugin() async {
    if (_localReady) return;
    try {
      timezone_data.initializeTimeZones();
      final localTz = await FlutterTimezone.getLocalTimezone();
      timezone.setLocalLocation(timezone.getLocation(localTz.identifier));
    } catch (_) {}

    try {
      await _local.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(),
        ),
      );
      if (defaultTargetPlatform == TargetPlatform.android) {
        final android = _local
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        await android?.createNotificationChannel(
          const AndroidNotificationChannel(
            _pushChannelId,
            'Deutschawy Updates & Reminders',
            description: 'Live Firebase push notifications and study alerts.',
            importance: Importance.high,
          ),
        );
      }
      _localReady = true;
    } catch (error) {
      debugPrint('Local notifications init skipped: $error');
    }
  }

  Future<void> _initMessagingAndSync() async {
    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      final prefs = await SharedPreferences.getInstance();
      final pushEnabled = prefs.getBool(_pushEnabledKey) ?? true;
      if (pushEnabled) {
        unawaited(requestPermissions());
      }

      _registeredSub?.cancel();
      _registeredSub = messaging.onRegistered.listen((token) {
        _fcmToken = token;
        unawaited(_syncDeviceProfile(localeCode: _currentLocale));
      });

      unawaited(
        messaging.register().timeout(
          const Duration(seconds: 6),
          onTimeout: () {},
        ).catchError((Object error) {
          debugPrint('FCM registration deferred (offline/emulator): $error');
        }),
      );

      if (pushEnabled) {
        unawaited(syncTopicSubscriptions(_currentLocale));
      }

      _onMessageSub?.cancel();
      _onMessageSub = FirebaseMessaging.onMessage.listen((message) async {
        await _handleIncomingRemoteMessage(message, showBanner: true);
      });

      _onOpenSub?.cancel();
      _onOpenSub = FirebaseMessaging.onMessageOpenedApp.listen((message) async {
        await _handleIncomingRemoteMessage(
          message,
          showBanner: false,
          markRead: true,
        );
      });

      final initial = await messaging.getInitialMessage().timeout(
        const Duration(seconds: 3),
        onTimeout: () => null,
      );
      if (initial != null) {
        await _handleIncomingRemoteMessage(
          initial,
          showBanner: false,
          markRead: true,
        );
      }

      _listenToFirestoreAnnouncements();
    } catch (error) {
      debugPrint('Firebase Messaging setup warning (offline safe): $error');
    }
  }

  void _listenToFirestoreAnnouncements() {
    if (!_firebaseReady || !_firestoreAvailable) return;
    _announcementsSub?.cancel();
    _announcementsSub = FirebaseFirestore.instance
        .collection('notifications')
        .orderBy('createdAt', descending: true)
        .limit(30)
        .snapshots(includeMetadataChanges: true)
        .listen(
          (snapshot) async {
            var updated = false;
            final existingIds = {for (final item in _cachedInbox) item.id};
            final next = [..._cachedInbox];

            for (final doc in snapshot.docs) {
              final data = doc.data();
              final targetLocale = data['locale']?.toString();
              if (targetLocale != null &&
                  targetLocale.isNotEmpty &&
                  targetLocale != 'all' &&
                  targetLocale != _currentLocale) {
                continue;
              }
              final id = 'fs_${doc.id}';
              if (existingIds.contains(id)) continue;

              final title =
                  data['title_$_currentLocale']?.toString() ??
                  data['title']?.toString() ??
                  'Deutschawy';
              final body =
                  data['body_$_currentLocale']?.toString() ??
                  data['body']?.toString() ??
                  '';
              if (body.isEmpty && title.isEmpty) continue;

              final rawCreated = data['createdAt'];
              final createdAt = rawCreated is Timestamp
                  ? rawCreated.toDate()
                  : DateTime.tryParse(rawCreated?.toString() ?? '') ??
                        DateTime.now();

              next.insert(
                0,
                AppNotificationItem(
                  id: id,
                  title: title,
                  body: body,
                  receivedAt: createdAt,
                  source: 'announcement',
                  route: data['route']?.toString(),
                  data: data,
                ),
              );
              updated = true;
            }

            if (updated) {
              next.sort((a, b) => b.receivedAt.compareTo(a.receivedAt));
              await _saveInboxToDisk(next);
            }
          },
          onError: (Object error) {
            if (error is FirebaseException &&
                error.code == 'permission-denied') {
              _firestoreAvailable = false;
              _announcementsSub?.cancel();
            }
            debugPrint('Firestore announcements stream paused: $error');
          },
        );
  }

  Future<bool> requestPermissions() async {
    var granted = true;
    if (_firebaseReady) {
      try {
        final settings = await FirebaseMessaging.instance
            .requestPermission(alert: true, badge: true, sound: true)
            .timeout(const Duration(seconds: 5));
        granted =
            settings.authorizationStatus == AuthorizationStatus.authorized ||
            settings.authorizationStatus == AuthorizationStatus.provisional;
      } catch (_) {}
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      try {
        final android = _local
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        final localGranted = await android?.requestNotificationsPermission();
        if (localGranted != null) granted = granted && localGranted;
      } catch (_) {}
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      try {
        final ios = _local
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >();
        final localGranted = await ios?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        if (localGranted != null) granted = granted && localGranted;
      } catch (_) {}
    }
    return granted;
  }

  Future<void> syncTopicSubscriptions(String localeCode) async {
    _currentLocale = localeCode;
    if (!_firebaseReady) return;
    final prefs = await SharedPreferences.getInstance();
    final pushEnabled = prefs.getBool(_pushEnabledKey) ?? true;
    if (!pushEnabled) return;

    try {
      final messaging = FirebaseMessaging.instance;
      await messaging
          .subscribeToTopic('deutschawy_all')
          .timeout(const Duration(seconds: 5));
      final prevLocale = prefs.getString(_subscribedLocaleKey);
      if (prevLocale != null && prevLocale != localeCode) {
        await messaging
            .unsubscribeFromTopic('deutschawy_$prevLocale')
            .timeout(const Duration(seconds: 5));
      }
      await messaging
          .subscribeToTopic('deutschawy_$localeCode')
          .timeout(const Duration(seconds: 5));
      await prefs.setString(_subscribedLocaleKey, localeCode);
      unawaited(_syncDeviceProfile(localeCode: localeCode));
    } catch (error) {
      debugPrint('Topic sync skipped (offline): $error');
    }
  }

  Future<void> setPushEnabled(bool enabled, String localeCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_pushEnabledKey, enabled);
    if (_firebaseReady) {
      try {
        final messaging = FirebaseMessaging.instance;
        if (enabled) {
          await requestPermissions();
          await syncTopicSubscriptions(localeCode);
        } else {
          await messaging
              .unsubscribeFromTopic('deutschawy_all')
              .timeout(const Duration(seconds: 5));
          await messaging
              .unsubscribeFromTopic('deutschawy_$localeCode')
              .timeout(const Duration(seconds: 5));
        }
        unawaited(
          _syncDeviceProfile(localeCode: localeCode, pushEnabled: enabled),
        );
      } catch (error) {
        debugPrint('Push toggle queued/offline: $error');
      }
    }
  }

  Future<bool> isPushEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_pushEnabledKey) ?? true;
  }

  Future<({bool enabled, int hour, int minute})> dailyReminderSettings() async {
    final prefs = await SharedPreferences.getInstance();
    return (
      enabled: prefs.getBool(_dailyReminderKey) ?? false,
      hour: prefs.getInt(_dailyHourKey) ?? 20,
      minute: prefs.getInt(_dailyMinuteKey) ?? 0,
    );
  }

  Future<bool> configureDailyReminder({
    required bool enabled,
    required int hour,
    required int minute,
    required String localeCode,
  }) async {
    await _initLocalPlugin();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_dailyReminderKey, enabled);
    await prefs.setInt(_dailyHourKey, hour);
    await prefs.setInt(_dailyMinuteKey, minute);

    if (!enabled) {
      await _local.cancel(id: _dailyReminderId);
      unawaited(
        _syncDeviceProfile(
          localeCode: localeCode,
          dailyReminderEnabled: false,
        ),
      );
      return true;
    }

    final permitted = await requestPermissions();
    if (!permitted) return false;

    final now = timezone.TZDateTime.now(timezone.local);
    var scheduled = timezone.TZDateTime(
      timezone.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    final title = switch (localeCode) {
      'ar' => 'وقت جرعة الألماني اليومية!',
      'de' => 'Zeit für dein tägliches Deutsch!',
      _ => 'Time for your daily German!',
    };
    final body = switch (localeCode) {
      'ar' => 'افتح Deutschawy وراجع كلماتك في 5 دقايق.',
      'de' => 'Öffne Deutschawy und wiederhole heute 5 Minuten.',
      _ => 'Open Deutschawy and review your vocabulary today.',
    };

    await _local.zonedSchedule(
      id: _dailyReminderId,
      title: title,
      body: body,
      scheduledDate: scheduled,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _pushChannelId,
          'Deutschawy Updates & Reminders',
          channelDescription: 'Daily study reminders and Firebase alerts.',
          importance: Importance.high,
          priority: Priority.high,
          color: Color(0xFFD93829),
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: 'daily_study',
    );

    unawaited(
      _syncDeviceProfile(localeCode: localeCode, dailyReminderEnabled: true),
    );
    return true;
  }

  Future<void> sendTestNotification({required String localeCode}) async {
    await _initLocalPlugin();
    final title = switch (localeCode) {
      'ar' => 'تذكير المراجعة شغال بنجاح',
      'de' => 'Lernerinnerungen funktionieren',
      _ => 'Study reminders are working',
    };
    final body = switch (localeCode) {
      'ar' => 'هتصلك تنبيهات الكلمات والمذاكرة هنا في شريط الإشعارات بانتظام.',
      'de' => 'Deine Vokabel- und Tageserinnerungen erscheinen genau hier.',
      _ => 'Your vocabulary and daily review alerts will appear right here.',
    };

    final id = DateTime.now().millisecondsSinceEpoch & 0x7fffffff;
    try {
      await _local.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            _pushChannelId,
            'Deutschawy Updates & Reminders',
            channelDescription:
                'Live Firebase push notifications and study alerts.',
            importance: Importance.high,
            priority: Priority.high,
            color: Color(0xFFD93829),
          ),
          iOS: DarwinNotificationDetails(),
        ),
      );
    } catch (error) {
      debugPrint('Local test banner error: $error');
    }

    await addLocalInboxNotification(
      AppNotificationItem(
        id: 'test_$id',
        title: title,
        body: body,
        receivedAt: DateTime.now(),
        source: _firebaseReady ? 'firebase' : 'local',
      ),
    );
  }

  /// Submits user feedback to Supabase (when signed in) and Firestore.
  Future<void> submitFeedback({
    required String message,
    required int rating,
    required String localeCode,
  }) async {
    final trimmed = message.trim();
    if (trimmed.isEmpty) return;

    final deviceId = await _getOrCreateDeviceId();
    var sentToSupabase = false;

    final client = SupabaseService.instance.client;
    final userId = SupabaseService.instance.currentUserId;
    if (client != null && userId != null) {
      await client
          .from('user_feedback')
          .insert({
            'user_id': userId,
            'device_id': deviceId,
            'message': trimmed,
            'rating': rating,
            'locale': localeCode,
            'platform': defaultTargetPlatform.name,
          })
          .timeout(const Duration(seconds: 8));
      sentToSupabase = true;
    }

    await ensureFirebaseCore();
    if (_firebaseReady && _firestoreAvailable) {
      try {
        await FirebaseFirestore.instance
            .collection('feedback')
            .add({
              'deviceId': deviceId,
              'userId': userId,
              'message': trimmed,
              'rating': rating,
              'locale': localeCode,
              'platform': defaultTargetPlatform.name,
              'createdAt': FieldValue.serverTimestamp(),
            })
            .timeout(const Duration(seconds: 5));
        return;
      } catch (error) {
        if (sentToSupabase) return;
        debugPrint('Firestore feedback warning: $error');
      }
    }

    if (!sentToSupabase) {
      throw StateError('No cloud feedback backend available');
    }
  }

  Future<void> syncAnnouncementsFromSupabase() async {
    final client = SupabaseService.instance.client;
    final userId = SupabaseService.instance.currentUserId;
    if (client == null || userId == null) return;
    try {
      final rows = await client
          .from('announcements')
          .select()
          .eq('is_active', true)
          .order('created_at', ascending: false)
          .limit(20)
          .timeout(const Duration(seconds: 8));
      if (rows.isEmpty) return;

      final existingIds = {for (final item in _cachedInbox) item.id};
      final next = [..._cachedInbox];
      var updated = false;

      for (final row in rows) {
        final id = 'sb_${row['id']}';
        if (existingIds.contains(id)) continue;
        final title =
            (row['title_$_currentLocale'] as String?)?.trim().isNotEmpty == true
                ? row['title_$_currentLocale'] as String
                : (row['title_en'] as String?) ??
                    (row['title_ar'] as String?) ??
                    'Deutschawy';
        final body =
            (row['body_$_currentLocale'] as String?)?.trim().isNotEmpty == true
                ? row['body_$_currentLocale'] as String
                : (row['body_en'] as String?) ??
                    (row['body_ar'] as String?) ??
                    '';
        if (title.isEmpty && body.isEmpty) continue;
        final createdAt =
            DateTime.tryParse(row['created_at'] as String? ?? '')?.toLocal() ??
            DateTime.now();
        next.insert(
          0,
          AppNotificationItem(
            id: id,
            title: title,
            body: body,
            receivedAt: createdAt,
            source: 'announcement',
            route: row['route'] as String?,
          ),
        );
        updated = true;
      }

      if (updated) {
        next.sort((a, b) => b.receivedAt.compareTo(a.receivedAt));
        await _saveInboxToDisk(next);
      }
    } catch (error) {
      debugPrint('Supabase announcements sync warning: $error');
    }
  }

  Future<void> _syncDeviceProfile({
    required String localeCode,
    bool? pushEnabled,
    bool? dailyReminderEnabled,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final deviceId = await _getOrCreateDeviceId();
    final isPush = pushEnabled ?? (prefs.getBool(_pushEnabledKey) ?? true);
    final isDaily =
        dailyReminderEnabled ?? (prefs.getBool(_dailyReminderKey) ?? false);
    final hour = prefs.getInt(_dailyHourKey) ?? 20;
    final minute = prefs.getInt(_dailyMinuteKey) ?? 0;

    final client = SupabaseService.instance.client;
    final userId = SupabaseService.instance.currentUserId;
    if (client != null && userId != null) {
      try {
        await client
            .from('user_devices')
            .upsert({
              'user_id': userId,
              'device_id': deviceId,
              'fcm_token': _fcmToken,
              'locale': localeCode,
              'platform': defaultTargetPlatform.name,
              'push_enabled': isPush,
              'daily_reminder_enabled': isDaily,
              'daily_reminder_hour': hour,
              'daily_reminder_minute': minute,
            }, onConflict: 'user_id,device_id')
            .timeout(const Duration(seconds: 6));
      } catch (error) {
        debugPrint('Supabase device sync warning: $error');
      }
    }

    if (!_firebaseReady || !_firestoreAvailable) return;
    try {
      await FirebaseFirestore.instance
          .collection('devices')
          .doc(deviceId)
          .set({
            'fcmToken': _fcmToken,
            'locale': localeCode,
            'platform': defaultTargetPlatform.name,
            'pushEnabled': isPush,
            'dailyReminderEnabled': isDaily,
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true))
          .timeout(const Duration(seconds: 5));
    } on FirebaseException catch (error) {
      if (error.code == 'permission-denied') {
        _firestoreAvailable = false;
      }
      debugPrint('Device sync skipped: $error');
    } catch (error) {
      debugPrint('Device sync queued/skipped: $error');
    }
  }

  Future<void> _handleIncomingRemoteMessage(
    RemoteMessage message, {
    required bool showBanner,
    bool markRead = false,
  }) async {
    final item = await persistRemoteMessage(message, markRead: markRead);
    if (item != null) {
      await _loadInboxFromDisk();
      if (showBanner && _localReady) {
        await _local.show(
          id: item.id.hashCode & 0x7fffffff,
          title: item.title,
          body: item.body,
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              _pushChannelId,
              'Deutschawy Updates & Reminders',
              channelDescription:
                  'Live Firebase push notifications and study alerts.',
              importance: Importance.high,
              priority: Priority.high,
              color: Color(0xFFD93829),
            ),
            iOS: DarwinNotificationDetails(),
          ),
          payload: item.route ?? item.id,
        );
      }
    }
  }

  static Future<AppNotificationItem?> persistRemoteMessage(
    RemoteMessage message, {
    bool markRead = false,
  }) async {
    final title =
        message.notification?.title ??
        message.data['title']?.toString() ??
        'Deutschawy';
    final body =
        message.notification?.body ?? message.data['body']?.toString() ?? '';
    if (title.isEmpty && body.isEmpty) return null;

    final item = AppNotificationItem(
      id:
          message.messageId ??
          'fcm_${DateTime.now().microsecondsSinceEpoch}',
      title: title,
      body: body,
      receivedAt: message.sentTime ?? DateTime.now(),
      source: 'firebase',
      read: markRead,
      route: message.data['route']?.toString(),
      data: message.data,
    );

    final prefs = await SharedPreferences.getInstance();
    final existing = _decodeList(prefs.getString(_inboxKey));
    final deduped = [
      item,
      for (final old in existing)
        if (old.id != item.id) old,
    ].take(60).toList();
    await prefs.setString(
      _inboxKey,
      jsonEncode([for (final entry in deduped) entry.toJson()]),
    );
    return item;
  }

  Future<void> addLocalInboxNotification(AppNotificationItem item) async {
    final next = [
      item,
      for (final old in _cachedInbox)
        if (old.id != item.id) old,
    ].take(60).toList();
    await _saveInboxToDisk(next);
  }

  Future<void> markAllRead() async {
    final next = [
      for (final item in _cachedInbox) item.copyWith(read: true),
    ];
    await _saveInboxToDisk(next);
  }

  Future<void> clearInbox() async {
    await _saveInboxToDisk(const []);
  }

  Future<void> _loadInboxFromDisk() async {
    final prefs = await SharedPreferences.getInstance();
    final loaded = _decodeList(prefs.getString(_inboxKey));
    _cachedInbox = loaded;
    if (!_inboxController.isClosed) {
      _inboxController.add(loaded);
    }
  }

  Future<void> _saveInboxToDisk(List<AppNotificationItem> list) async {
    _cachedInbox = list;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _inboxKey,
      jsonEncode([for (final entry in list) entry.toJson()]),
    );
    if (!_inboxController.isClosed) {
      _inboxController.add(list);
    }
  }

  static List<AppNotificationItem> _decodeList(String? raw) {
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw) as List;
      return [
        for (final entry in decoded)
          AppNotificationItem.fromJson(
            Map<String, dynamic>.from(entry as Map),
          ),
      ];
    } catch (_) {
      return const [];
    }
  }

  Future<String> _getOrCreateDeviceId() async {
    final prefs = await SharedPreferences.getInstance();
    var id = prefs.getString(_deviceIdKey);
    if (id == null || id.isEmpty) {
      id = 'dev_${DateTime.now().microsecondsSinceEpoch}';
      await prefs.setString(_deviceIdKey, id);
    }
    return id;
  }
}
