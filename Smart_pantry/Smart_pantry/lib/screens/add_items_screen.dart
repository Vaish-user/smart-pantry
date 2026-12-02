import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/pantry_item.dart';
import '../navigation/main_tab_navigation.dart';
import '../services/pantry_service.dart';
import '../services/session_service.dart';
import 'settings_screen.dart';

class AddItemsScreen extends StatefulWidget {
  const AddItemsScreen({super.key, this.reloadListenable});

  final Listenable? reloadListenable;

  static const Color _headerColor = Color(0xFFB0BEA8);
  static const Color _searchFill = Color(0xFFDDE6D5);
  static const Color _searchBorder = Color(0xFF74876D);
  static const Color _pillFill = Color(0xFFA8B79F);

  @override
  State<AddItemsScreen> createState() => _AddItemsScreenState();
}

class _AddItemsScreenState extends State<AddItemsScreen> {
  List<PantryItem> _items = [];
  bool _busy = false;
  final TextEditingController _filter = TextEditingController();

  @override
  void initState() {
    super.initState();
    widget.reloadListenable?.addListener(_onReloadSignal);
    _load();
  }

  @override
  void didUpdateWidget(AddItemsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reloadListenable != widget.reloadListenable) {
      oldWidget.reloadListenable?.removeListener(_onReloadSignal);
      widget.reloadListenable?.addListener(_onReloadSignal);
    }
  }

  @override
  void dispose() {
    _filter.dispose();
    widget.reloadListenable?.removeListener(_onReloadSignal);
    super.dispose();
  }

  void _onReloadSignal() {
    if (!mounted) return;
    _load();
  }

  Future<void> _load() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (!mounted) return;
    if (uid == null) return;

    setState(() => _busy = true);

    try {
      final data = await PantryService.instance.fetchItems(uid);
      if (!mounted) return;

      setState(() {
        _items = data;
        _busy = false;
      });
    } on FirebaseException catch (e) {
      debugPrint('Add items load failed: ${e.code} ${e.message}');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not load pantry (${e.code})')),
      );
      setState(() => _busy = false);
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = false);
    }
  }

  Future<void> _remove(PantryItem item) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (!mounted) return;
    if (uid == null) return;

    setState(() => _busy = true);

    try {
      await PantryService.instance.deleteItem(uid, item.id);
      if (!mounted) return;
      await _load();
    } on FirebaseException catch (e) {
      debugPrint('Delete pantry item failed: ${e.code} ${e.message}');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not delete (${e.code})')),
      );
      setState(() => _busy = false);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not delete: $e')),
      );
      setState(() => _busy = false);
    }
  }

  Future<void> _addManual() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (!mounted) return;
    if (uid == null) return;

    final name = TextEditingController();
    final qty = TextEditingController(text: '1');
    final expiry = TextEditingController();

    try {
      final ok = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            "Add Item",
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
                  labelText: "Name",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: qty,
                decoration: InputDecoration(
                  labelText: "Quantity",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: expiry,
                decoration: InputDecoration(
                  labelText: "Expiry (YYYY-MM-DD)",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.of(dialogContext).maybePop(false),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                if (name.text.trim().isEmpty) return;
                Navigator.of(dialogContext).pop(true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF9FB39F),
                foregroundColor: Colors.white,
              ),
              child: const Text("Add"),
            ),
          ],
        ),
      );

      if (!mounted) return;
      if (ok != true) return;

      final item = PantryItem(
        id: '',
        name: name.text.trim(),
        quantity: int.tryParse(qty.text) ?? 1,
        expiryDate: expiry.text.trim(),
        category: 'Other',
      );

      setState(() => _busy = true);

      try {
        await PantryService.instance.addItem(uid, item);
        if (!mounted) return;
        await _load();
        if (!mounted) return;
        MainTabNavigation.pingDataReload();
        final nav = Navigator.of(context);
        if (nav.canPop()) {
          nav.pop(true);
        }
      } on FirebaseException catch (e) {
        debugPrint('Add pantry item failed: ${e.code} ${e.message}');
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not add (${e.code})')),
        );
        setState(() => _busy = false);
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not add: $e')),
        );
        setState(() => _busy = false);
      }
    } finally {
      name.dispose();
      qty.dispose();
      expiry.dispose();
    }
  }

  Future<void> _edit(PantryItem item) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (!mounted) return;
    if (uid == null) return;

    final name = TextEditingController(text: item.name);

    try {
      final ok = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            "Edit Item",
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 18,
            ),
          ),
          content: TextField(
            controller: name,
            decoration: InputDecoration(
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.of(dialogContext).maybePop(false),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                if (name.text.trim().isEmpty) return;
                Navigator.of(dialogContext).pop(true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF9FB39F),
                foregroundColor: Colors.white,
              ),
              child: const Text("Save"),
            ),
          ],
        ),
      );

      if (!mounted) return;
      if (ok != true) return;

      final updated = PantryItem(
        id: item.id,
        name: name.text.trim(),
        quantity: item.quantity,
        expiryDate: item.expiryDate,
        category: item.category,
      );

      setState(() => _busy = true);
      try {
        await PantryService.instance.updateItem(uid, item.id, updated);
        if (!mounted) return;
        await _load();
        if (!mounted) return;
        MainTabNavigation.pingDataReload();
      } on FirebaseException catch (e) {
        debugPrint('Update pantry item failed: ${e.code} ${e.message}');
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save (${e.code})')),
        );
        setState(() => _busy = false);
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save: $e')),
        );
        setState(() => _busy = false);
      }
    } finally {
      name.dispose();
    }
  }

  void _onConfirmDone() {
    if (!mounted) return;
    MainTabNavigation.pingDataReload();
    final nav = Navigator.of(context);
    if (nav.canPop()) {
      nav.maybePop();
    } else {
      MainTabNavigation.goToHome();
    }
  }

  String _expiryLabel(PantryItem item) {
    return "Expiry: ${item.expiryDate}";
  }

  List<PantryItem> get _visibleItems {
    final String query = _filter.text.trim().toLowerCase();
    if (query.isEmpty) return _items;
    return _items
        .where((e) => e.name.toLowerCase().contains(query))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final nav = Navigator.of(context);
    return PopScope(
      canPop: nav.canPop(),
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && mounted) {
          MainTabNavigation.goToHome();
        }
      },
      child: Scaffold(
      backgroundColor: MainTabNavigation.shellBackground,
      appBar: AppBar(
        title: const Text(
          "Add Items",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AddItemsScreen._headerColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, size: 22),
            onPressed: () {
              if (!mounted) return;
              Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => SettingsScreen()),
              );
            },
          )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFDDE6D5), width: 1.5),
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
                  const Icon(Icons.search, color: Color(0xFF6B7268), size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _filter,
                      onChanged: (_) {
                        if (mounted) setState(() {});
                      },
                      decoration: const InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        hintText: 'Search items…',
                        hintStyle: TextStyle(color: Color(0xFF6B7268)),
                      ),
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Added Items",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2C312B),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                TextButton(
                  onPressed: _addManual,
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF9FB39F),
                  ),
                  child: const Text(
                    "Add",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: _busy
                ? const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF9FB39F),
                    ),
                  )
                : _items.isEmpty
                    ? Center(
                        child: Container(
                          padding: const EdgeInsets.all(32),
                          margin: const EdgeInsets.all(16),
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
                            "No items yet",
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(0xFF6B7268),
                            ),
                          ),
                        ),
                      )
                    : _visibleItems.isEmpty
                        ? Center(
                            child: Container(
                              padding: const EdgeInsets.all(32),
                              margin: const EdgeInsets.all(16),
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
                                "No matches",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF6B7268),
                                ),
                              ),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: _visibleItems.length,
                            itemBuilder: (context, i) {
                              final item = _visibleItems[i];
                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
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
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  title: Text(
                                    item.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                      color: Color(0xFF2C312B),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      _expiryLabel(item),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF6B7268),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(
                                          Icons.edit,
                                          size: 20,
                                          color: Color(0xFF6B7268),
                                        ),
                                        onPressed: () => _edit(item),
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.delete,
                                          size: 20,
                                          color: Color(0xFFE57373),
                                        ),
                                        onPressed: () => _remove(item),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _onConfirmDone,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF9FB39F),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "Confirm",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
    );
  }
}