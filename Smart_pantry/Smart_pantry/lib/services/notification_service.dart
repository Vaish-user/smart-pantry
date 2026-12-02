import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/pantry_item.dart';

void _notificationResponseDispatcher(NotificationResponse response) {
  NotificationService.instance.handleNotificationResponse(response);
}

/// Local expiry reminders (scheduled on-device; fire while offline once scheduled).
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  /// Set in [main] before [init] — opens [RecipeSuggestionsScreen] when non-null.
  static bool Function()? openRecipeSuggestionsHandler;

  static const _channelId = 'smart_pantry_expiry';
  static const _iosCategoryId = 'smart_pantry_expiry_recipes';
  static const _actionViewRecipes = 'view_recipes';
  static const _payloadOpenRecipes = 'expiry_open_recipes';
  // Flip to true for examiner demo: notifications fire in seconds.
  static const bool demoMode = false;
  static const int demoDelaySeconds = 15;

  static const _kindDayBefore = 'exp_m1';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _ready = false;
  bool _pendingOpenRecipes = false;

  static int notificationId(String key, String kind) =>
      (Object.hash(key, kind) & 0x7FFFFFFF);

  Future<void> init() async {
    if (_ready) return;

    tzdata.initializeTimeZones();
    try {
      final name = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(name));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    final iosInit = DarwinInitializationSettings(
      notificationCategories: [
        DarwinNotificationCategory(
          _iosCategoryId,
          actions: <DarwinNotificationAction>[
            DarwinNotificationAction.plain(
              _actionViewRecipes,
              'View Recipes',
              options: <DarwinNotificationActionOption>{
                DarwinNotificationActionOption.foreground,
              },
            ),
          ],
        ),
      ],
    );
    final initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _notificationResponseDispatcher,
    );

    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp == true) {
      final response = launch!.notificationResponse;
      if (response != null && _shouldOpenRecipes(response)) {
        _pendingOpenRecipes = true;
      }
    }

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      await requestPermissions();
      const channel = AndroidNotificationChannel(
        _channelId,
        'Expiry reminders',
        description:
            'Reminder one day before pantry item expiry',
        importance: Importance.defaultImportance,
      );
      await android.createNotificationChannel(channel);
    }

    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    await ios?.requestPermissions(alert: true, badge: true, sound: true);

    _ready = true;
  }

  /// Requests notification-related permissions (Android 13+, iOS).
  Future<void> requestPermissions() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      await android.requestNotificationsPermission();
      await android.requestExactAlarmsPermission();
    }

    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    await ios?.requestPermissions(alert: true, badge: true, sound: true);
  }

  /// Call from [MainTabNavigation] after mount to handle cold start from a notification.
  void consumePendingLaunchNavigation() {
    if (!_pendingOpenRecipes) return;
    _pendingOpenRecipes = false;
    openRecipeSuggestionsHandler?.call();
  }

  void handleNotificationResponse(NotificationResponse response) {
    if (!_shouldOpenRecipes(response)) return;
    _openRecipeSuggestionsDeferred();
  }

  static bool _shouldOpenRecipes(NotificationResponse response) {
    if (response.payload == _payloadOpenRecipes) return true;
    if (response.actionId == _actionViewRecipes) return true;
    return false;
  }

  void _openRecipeSuggestionsDeferred() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final fn = openRecipeSuggestionsHandler;
      if (fn != null && fn()) return;
    });
  }

  Future<void> cancelExpiryReminders(String itemId) async {
    if (!_ready) await init();
    await _plugin.cancel(notificationId(itemId, _kindDayBefore));
  }

  /// Schedules one reminder (1 day before expiry) for the given item.
  Future<void> scheduleExpiryReminders(PantryItem item) async {
    if (!_ready) await init();
    if (kIsWeb) return;
    if (defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      return;
    }

    final expiry = PantryItem.parseExpiryDate(item.expiryDate);
    if (expiry == null) return;

    await cancelExpiryReminders(item.id);
    await _scheduleWithKey(
      notificationKey: item.id,
      expiryDate: expiry,
      itemName: item.name,
    );
  }

  /// Public API requested by app flow for newly added items.
  Future<void> scheduleExpiryNotification(
    DateTime expiryDate,
    String itemName,
    {String? notificationKey}
  ) async {
    if (!_ready) await init();
    if (kIsWeb) return;
    if (defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      return;
    }

    final key = notificationKey ??
        '$itemName|${expiryDate.year}-${expiryDate.month}-${expiryDate.day}';
    await _plugin.cancel(notificationId(key, _kindDayBefore));
    await _scheduleWithKey(
      notificationKey: key,
      expiryDate: expiryDate,
      itemName: itemName,
    );
  }

  Future<void> _scheduleWithKey({
    required String notificationKey,
    required DateTime expiryDate,
    required String itemName,
  }) async {
    final displayName = itemName.trim().isEmpty ? 'Item' : itemName.trim();
    final when = demoMode
        ? tz.TZDateTime.now(tz.local).add(
            Duration(seconds: demoDelaySeconds),
          )
        : _productionScheduleTime(expiryDate);
    if (!when.isAfter(tz.TZDateTime.now(tz.local))) return;

    const title = 'Expiry Alert ⚠️';
    final body = '$displayName expires tomorrow';

    await _plugin.zonedSchedule(
      notificationId(notificationKey, _kindDayBefore),
      title,
      body,
      when,
      NotificationDetails(
        android: const AndroidNotificationDetails(
          _channelId,
          'Expiry reminders',
          channelDescription: 'Reminder one day before pantry item expiry',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: const DarwinNotificationDetails(
          subtitle: 'Smart Pantry',
          presentList: true,
          presentBanner: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: _payloadOpenRecipes,
    );
  }

  tz.TZDateTime _productionScheduleTime(DateTime expiryDate) {
    final expiryDay = DateTime(expiryDate.year, expiryDate.month, expiryDate.day);
    final dayBefore = expiryDay.subtract(const Duration(days: 1));
    return _nextNineAm(dayBefore);
  }

  tz.TZDateTime _nextNineAm(DateTime calendarDay) {
    final loc = tz.local;
    return tz.TZDateTime(
      loc,
      calendarDay.year,
      calendarDay.month,
      calendarDay.day,
      9,
    );
  }

}
