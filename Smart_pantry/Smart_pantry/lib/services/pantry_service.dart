import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/pantry_item.dart';
import 'notification_service.dart';

class PantryService {
  PantryService._();
  static final PantryService instance = PantryService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _itemsCol(String userId) =>
      _db.collection('users').doc(userId).collection('pantry');

  PantryItem _fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final merged = Map<String, dynamic>.from(doc.data() ?? {});
    merged.remove('status');
    merged['id'] = doc.id;
    final base = PantryItem.fromJson(merged);
    final status = PantryItem.statusFromExpiry(base.expiryDate);
    return status == null ? base : base.copyWith(status: status);
  }

  Map<String, dynamic> _toMap(PantryItem item) => {
        'name': item.name,
        'quantity': item.quantity,
        'expiry_date': item.expiryDate,
        'category': item.category,
      };

  Future<List<PantryItem>> fetchItems(String userId) async {
    final snap = await _itemsCol(userId).get();
    final items = snap.docs.map(_fromDoc).toList();
    int sortKey(PantryItem e) {
      final d = PantryItem.parseExpiryDate(e.expiryDate);
      if (d == null) return 1 << 30;
      return d.millisecondsSinceEpoch;
    }

    items.sort((a, b) => sortKey(a).compareTo(sortKey(b)));
    return items;
  }

  Future<String> addItem(String userId, PantryItem item) async {
    final doc = _itemsCol(userId).doc();
    final stored = item.copyWith(id: doc.id);
    await doc.set(_toMap(stored));
    final expiry = PantryItem.parseExpiryDate(stored.expiryDate);
    if (expiry != null) {
      await NotificationService.instance.scheduleExpiryNotification(
        expiry,
        stored.name,
        notificationKey: stored.id,
      );
    }
    return doc.id;
  }

  Future<void> updateItem(
    String userId,
    String itemId,
    PantryItem data,
  ) async {
    final stored = data.copyWith(id: itemId);
    await _itemsCol(userId).doc(itemId).update(_toMap(stored));
    await NotificationService.instance.cancelExpiryReminders(itemId);
    await NotificationService.instance.scheduleExpiryReminders(stored);
  }

  Future<void> deleteItem(String userId, String itemId) async {
    await NotificationService.instance.cancelExpiryReminders(itemId);
    await _itemsCol(userId).doc(itemId).delete();
  }
}
