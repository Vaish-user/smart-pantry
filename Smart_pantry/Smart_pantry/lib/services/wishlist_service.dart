import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/pantry_item.dart';
import '../models/wishlist_item.dart';
import 'pantry_service.dart';

class WishlistService {
  WishlistService._();
  static final WishlistService instance = WishlistService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _col(String userId) =>
      _db.collection('users').doc(userId).collection('wishlist');

  Stream<QuerySnapshot<Map<String, dynamic>>> watchItems(String userId) {
    return _col(userId).snapshots();
  }

  Future<void> addItem(String userId, WishlistItem item) async {
    await _col(userId).add(item.toMap());
  }

  Future<void> deleteItem(String userId, String itemId) async {
    await _col(userId).doc(itemId).delete();
  }

  /// Adds to pantry (expiry `TBD` until user edits) then removes from wishlist.
  Future<void> moveToPantry(String userId, WishlistItem item) async {
    final pantryItem = PantryItem(
      id: '',
      name: item.name,
      quantity: item.quantity,
      expiryDate: 'TBD',
      category: 'Other',
    );
    await PantryService.instance.addItem(userId, pantryItem);
    await deleteItem(userId, item.id);
  }
}
