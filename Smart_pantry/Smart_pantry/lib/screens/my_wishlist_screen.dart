import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/wishlist_item.dart';
import '../navigation/main_tab_navigation.dart';
import '../services/session_service.dart';
import '../services/wishlist_service.dart';
import 'settings_screen.dart';

class MyWishlistScreen extends StatefulWidget {
  const MyWishlistScreen({super.key});

  static const Color _headerColor = Color(0xFFAAB9A1);
  static const Color _screenColor = Color(0xFFF8F8F4);
  static const Color _rowColor = Color(0xFFDDE5D8);
  static const Color _buttonFill = Color(0xFFA8B79F);
  static const Color _buttonOutline = Color(0xFF7B8A75);
  static const Color _textDark = Color(0xFF2C312B);
  static const Color _textMuted = Color(0xFF4D544A);
  static const Color _searchFill = Color(0xFFDDE6D5);

  static const List<String> _fallbackAssets = [
    'assets/images/wishlist_dark_chocolate.png',
    'assets/images/wishlist_peanut_butter.png',
    'assets/images/wishlist_cooking_oil.png',
    'assets/images/wishlist_oats.png',
  ];

  @override
  State<MyWishlistScreen> createState() => _MyWishlistScreenState();
}

class _MyWishlistScreenState extends State<MyWishlistScreen> {
  final TextEditingController _filter = TextEditingController();
  String? _uid;
  bool _actionBusy = false;

  @override
  void initState() {
    super.initState();
    _uid = FirebaseAuth.instance.currentUser?.uid;
  }

  @override
  void dispose() {
    _filter.dispose();
    super.dispose();
  }

  Future<void> _addItem(BuildContext context) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (!mounted) return;
    if (uid == null || uid.isEmpty) return;

    final name = TextEditingController();
    final qty = TextEditingController(text: '1');

    if (!context.mounted) {
      name.dispose();
      qty.dispose();
      return;
    }

    try {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            'Add to wishlist',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 18,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                decoration: InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: qty,
                decoration: InputDecoration(
                  labelText: 'Quantity',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Color(0xFF6B7268)),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF9FB39F),
                foregroundColor: Colors.white,
              ),
              child: const Text('Add'),
            ),
          ],
        ),
      );

      if (ok != true || name.text.trim().isEmpty) return;

      try {
        await WishlistService.instance.addItem(
          uid,
          WishlistItem(
            id: '',
            name: name.text.trim(),
            quantity: int.tryParse(qty.text) ?? 1,
          ),
        );
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Added to wishlist')),
        );
      } on FirebaseException catch (e) {
        debugPrint('Wishlist add failed: ${e.code} ${e.message}');
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not add (${e.code})')),
        );
      } catch (e) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not add: $e')),
        );
      }
    } finally {
      name.dispose();
      qty.dispose();
    }
  }

  Future<void> _remove(
    BuildContext context,
    String uid,
    WishlistItem item,
  ) async {
    if (_actionBusy) return;
    _actionBusy = true;
    try {
      await WishlistService.instance.deleteItem(uid, item.id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Removed')),
      );
    } on FirebaseException catch (e) {
      debugPrint('Wishlist delete failed: ${e.code} ${e.message}');
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not remove (${e.code})')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not remove: $e')),
      );
    } finally {
      _actionBusy = false;
    }
  }

  Future<void> _moveToPantry(
    BuildContext context,
    String uid,
    WishlistItem item,
  ) async {
    if (_actionBusy) return;
    _actionBusy = true;
    try {
      await WishlistService.instance.moveToPantry(uid, item);
      MainTabNavigation.pingDataReload();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Moved to pantry')),
      );
    } on FirebaseException catch (e) {
      debugPrint('Wishlist move failed: ${e.code} ${e.message}');
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not move (${e.code})')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not move: $e')),
      );
    } finally {
      _actionBusy = false;
    }
  }

  List<WishlistItem> _visibleItems(List<WishlistItem> items) {
    final String query = _filter.text.trim().toLowerCase();
    if (query.isEmpty) return items;
    return items
        .where((e) => e.name.toLowerCase().contains(query))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyWishlistScreen._screenColor,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              color: MyWishlistScreen._headerColor,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          MainTabNavigation.goToHome();
                        },
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: const Color(0xFFBFCCB7),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFF8C9C82),
                              width: 1,
                            ),
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new,
                            size: 16,
                            color: MyWishlistScreen._textDark,
                          ),
                        ),
                      ),
                      const Expanded(
                        child: Center(
                          child: Text(
                            'My Wishlist',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 18,
                              color: MyWishlistScreen._textDark,
                            ),
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => SettingsScreen()),
                          );
                        },
                        child: const Icon(
                          Icons.settings,
                          size: 24,
                          color: MyWishlistScreen._textDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: MyWishlistScreen._buttonOutline,
                        width: 1.5,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x08000000),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.search, size: 20, color: Color(0xFF6B7268)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _filter,
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(
                              isDense: true,
                              border: InputBorder.none,
                              hintText: 'Search wishlist…',
                              hintStyle: TextStyle(color: Color(0xFF6B7268)),
                            ),
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                        const Icon(Icons.mic_none, size: 20, color: Color(0xFF6B7268)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Save Items to Purchase Later',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF6B7268),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: _uid == null
                          ? const Center(
                              child: CircularProgressIndicator(
                                color: Color(0xFF9FB39F),
                              ),
                            )
                          : _uid!.isEmpty
                              ? Center(
                                  child: Container(
                                    padding: const EdgeInsets.all(24),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Color(0x08000000),
                                          blurRadius: 8,
                                          offset: Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: const Text(
                                      'Sign in to sync',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Color(0xFF6B7268),
                                      ),
                                    ),
                                  ),
                                )
                              : StreamBuilder<
                                  QuerySnapshot<Map<String, dynamic>>>(
                                  stream: WishlistService.instance
                                      .watchItems(_uid!),
                                  builder: (context, snapshot) {
                                if (snapshot.hasError) {
                                  return Center(
                                    child: Container(
                                      padding: const EdgeInsets.all(24),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Text(
                                        'Could not load wishlist',
                                        style: TextStyle(
                                          color: Colors.red.shade800,
                                          fontSize: 14,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  );
                                }
                                if (!snapshot.hasData) {
                                  return const Center(
                                    child: CircularProgressIndicator(
                                      color: Color(0xFF9FB39F),
                                    ),
                                  );
                                }
                                final docs = snapshot.data!.docs;
                                final items = docs
                                    .map(
                                      (d) => WishlistItem.fromDoc(
                                        d.id,
                                        d.data(),
                                      ),
                                    )
                                    .toList()
                                  ..sort(
                                  (a, b) => a.name
                                      .toLowerCase()
                                      .compareTo(b.name.toLowerCase()),
                                );
                                if (items.isEmpty) {
                                  return Center(
                                    child: Container(
                                      padding: const EdgeInsets.all(32),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(16),
                                        boxShadow: const [
                                          BoxShadow(
                                            color: Color(0x08000000),
                                            blurRadius: 8,
                                            offset: Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: const Text(
                                        'No items yet',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Color(0xFF6B7268),
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  );
                                }
                                final visible = _visibleItems(items);
                                if (visible.isEmpty) {
                                  return Center(
                                    child: Container(
                                      padding: const EdgeInsets.all(32),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: const Text(
                                        'No matches',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Color(0xFF6B7268),
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  );
                                }
                                return ListView.builder(
                                  itemCount: visible.length,
                                  itemBuilder: (context, i) {
                                    final item = visible[i];
                                    final assetIndex = i %
                                            MyWishlistScreen._fallbackAssets.length;
                                    final asset = MyWishlistScreen._fallbackAssets[assetIndex.abs()];
                                    return _WishlistItemCard(
                                      title: item.name,
                                      quantity: 'Quantity: ${item.quantity}',
                                      image: asset,
                                      onMove: () =>
                                          _moveToPantry(context, _uid!, item),
                                      onRemove: () =>
                                          _remove(context, _uid!, item),
                                    );
                                  },
                                );
                              },
                            ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF9FB39F),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            onPressed: () => _addItem(context),
                            child: const Text(
                              '+ Add More Items',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF9FB39F),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              side: const BorderSide(
                                color: Color(0xFF9FB39F),
                                width: 1.5,
                              ),
                            ),
                            onPressed: () => MainTabNavigation.goToPantry(),
                            child: const Text(
                              'View Pantry',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WishlistItemCard extends StatelessWidget {
  final String title;
  final String quantity;
  final String image;
  final VoidCallback onMove;
  final VoidCallback onRemove;

  const _WishlistItemCard({
    required this.title,
    required this.quantity,
    required this.image,
    required this.onMove,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F8F4),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Image.asset(
              image,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.inventory_2, color: Color(0xFF6B7268)),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: Color(0xFF2C312B),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  quantity,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B7268),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 72,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ElevatedButton(
                  onPressed: onMove,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF9FB39F),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Move',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 6),
                TextButton(
                  onPressed: onRemove,
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFE57373),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                  ),
                  child: const Text(
                    'Remove',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
