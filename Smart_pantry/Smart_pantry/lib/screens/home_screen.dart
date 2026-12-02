import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/pantry_item.dart';
import '../navigation/main_tab_navigation.dart';
import '../services/pantry_service.dart';
import '../services/session_service.dart';
import 'recipe_suggestions_screen.dart';
import 'search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.reloadListenable});

  final Listenable? reloadListenable;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<PantryItem> _items = [];
  String _name = "User";
  bool _loading = true;
  int _used = 0;
  bool _loadInFlight = false;
  bool _reloadQueued = false;

  @override
  void initState() {
    super.initState();
    widget.reloadListenable?.addListener(_onReloadSignal);
    _load();
  }

  @override
  void didUpdateWidget(HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reloadListenable != widget.reloadListenable) {
      oldWidget.reloadListenable?.removeListener(_onReloadSignal);
      widget.reloadListenable?.addListener(_onReloadSignal);
    }
  }

  @override
  void dispose() {
    widget.reloadListenable?.removeListener(_onReloadSignal);
    super.dispose();
  }

  void _onReloadSignal() {
    if (!mounted) return;
    _load();
  }

  Future<void> _load() async {
    if (_loadInFlight) {
      _reloadQueued = true;
      return;
    }
    _loadInFlight = true;

    final session = SessionService.instance;

    try {
      await session.init();

      final authUser = FirebaseAuth.instance.currentUser;
      final uid = authUser?.uid;
      String? name = await session.displayName;

      if (uid != null && uid.isNotEmpty) {
        final doc =
            await FirebaseFirestore.instance.collection('users').doc(uid).get();
        final firestoreName = (doc.data()?['name'] as String?)?.trim();
        if (firestoreName != null && firestoreName.isNotEmpty) {
          name = firestoreName;
          await session.setDisplayName(firestoreName);
        }
      }

      if (!mounted) return;

      setState(() {
        _name = name ?? "User";
        _loading = true;
      });

      if (uid == null) {
        setState(() => _loading = false);
        return;
      }

      final items = await PantryService.instance.fetchItems(uid);
      final used = await session.usedItemsThisWeek;

      if (!mounted) return;

      setState(() {
        _items = items;
        _used = used;
        _loading = false;
      });
    } on FirebaseException catch (e) {
      debugPrint('Home load Firestore failed: ${e.code} ${e.message}');
      if (!mounted) return;
      setState(() {
        _loading = false;
        _items = [];
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to load data (${e.code})")),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _items = [];
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to load data")),
      );
    } finally {
      _loadInFlight = false;
      if (_reloadQueued) {
        _reloadQueued = false;
        if (mounted) _load();
      }
    }
  }

  int get total => _items.length;

  int get expiring =>
      _items.where((e) => (e.status ?? "").contains("Exp")).length;

  List<PantryItem> get topItems => _items.take(4).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MainTabNavigation.shellBackground,
      appBar: AppBar(
        title: Text(
          "Hello $_name",
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: const Color(0xFF9FB39F),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.person, size: 22),
            onPressed: () => MainTabNavigation.goToProfile(),
          )
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF9FB39F),
              ),
            )
          : RefreshIndicator(
              onRefresh: _load,
              color: const Color(0xFF9FB39F),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SearchScreen(),
                        ),
                      );
                    },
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
                            child: Text(
                              "Search pantry...",
                              style: const TextStyle(
                                color: Color(0xFF6B7268),
                                fontSize: 14,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _statCard("Total", total),
                      _statCard("Expiring", expiring),
                      _statCard("Used", _used),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    "Expiring Soon",
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      color: Color(0xFF2C312B),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _items.isEmpty
                      ? Container(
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
                          child: const Center(
                            child: Text(
                              "No items yet\nAdd items to see here",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                color: Color(0xFF6B7268),
                              ),
                            ),
                          ),
                        )
                      : GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: topItems.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 2.15,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                          itemBuilder: (_, i) {
                            final item = topItems[i];

                            return Card(
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              color: Colors.white,
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      item.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                        color: Color(0xFF2C312B),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      item.expiryDate,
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
                            );
                          },
                        ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const RecipeSuggestionsScreen(),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF9FB39F),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          icon: const Icon(Icons.restaurant, size: 18),
                          label: const Text(
                            "Recipes",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => MainTabNavigation.goToPantry(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF9FB39F),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text(
                            "Add Item",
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
    );
  }

  Widget _statCard(String title, int value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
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
        child: Column(
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF6B7268),
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Text(
              "$value",
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF2C312B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
