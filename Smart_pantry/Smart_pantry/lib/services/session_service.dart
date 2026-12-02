import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SessionService {
  SessionService._();

  static final SessionService instance = SessionService._();

  static const _kUserId = 'sp_user_id';
  static const _kEmail = 'sp_user_email';
  static const _kDisplayName = 'sp_display_name';
  static const _kUsedWeekKey = 'sp_used_week_key';
  static const _kUsedCount = 'sp_used_count';

  late final StreamController<String?> _authController =
      StreamController<String?>.broadcast(
    onListen: () {
      scheduleMicrotask(() => _emitCurrentUserId());
    },
  );

  /// Broadcast of the current session user id (null when logged out).
  Stream<String?> get authUserIdStream => _authController.stream;

  Future<void> _emitCurrentUserId() async {
    await init();
    if (!_authController.isClosed) {
      _authController.add(await userId);
    }
  }

  void _notifyAuthChanged() {
    scheduleMicrotask(() => _emitCurrentUserId());
  }

  /// Calendar week bucket for "used this week" (local device stat).
  String _weekBucket(DateTime d) {
    final start = DateTime(d.year);
    final week = ((d.difference(start).inDays) / 7).floor();
    return '${d.year}-W$week';
  }

  /// Items removed from pantry this calendar week (proxy for "used").
  Future<int> get usedItemsThisWeek async {
    await init();
    final bucket = _weekBucket(DateTime.now());
    final stored = _prefs!.getString(_kUsedWeekKey);
    if (stored != bucket) {
      await _prefs!.setString(_kUsedWeekKey, bucket);
      await _prefs!.setInt(_kUsedCount, 0);
      return 0;
    }
    return _prefs!.getInt(_kUsedCount) ?? 0;
  }

  Future<void> recordPantryItemRemoved() async {
    await init();
    final bucket = _weekBucket(DateTime.now());
    final stored = _prefs!.getString(_kUsedWeekKey);
    if (stored != bucket) {
      await _prefs!.setString(_kUsedWeekKey, bucket);
      await _prefs!.setInt(_kUsedCount, 1);
    } else {
      final n = (_prefs!.getInt(_kUsedCount) ?? 0) + 1;
      await _prefs!.setInt(_kUsedCount, n);
    }
  }

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  Future<String?> get userId async {
    await init();
    return _prefs!.getString(_kUserId);
  }

  Future<String?> get email async {
    await init();
    return _prefs!.getString(_kEmail);
  }

  Future<String?> get displayName async {
    await init();
    return _prefs!.getString(_kDisplayName);
  }

  Future<void> setSession({
    required String userId,
    required String email,
  }) async {
    await init();
    await _prefs!.setString(_kUserId, userId);
    await _prefs!.setString(_kEmail, email);
    _notifyAuthChanged();
  }

  Future<void> setDisplayName(String name) async {
    await init();
    await _prefs!.setString(_kDisplayName, name);
  }

  Future<void> clear() async {
    await init();
    await _prefs!.remove(_kUserId);
    await _prefs!.remove(_kEmail);
    await _prefs!.remove(_kDisplayName);
    try {
      await FirebaseAuth.instance.signOut();
    } catch (_) {}
    _notifyAuthChanged();
  }
}
