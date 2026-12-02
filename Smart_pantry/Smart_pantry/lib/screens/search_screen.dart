import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/pantry_item.dart';
import '../services/pantry_service.dart';
import '../services/session_service.dart';
import '../navigation/main_tab_navigation.dart';
import 'settings_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  static const Color _primary = Color(0xFFB2C0AB);

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _search = TextEditingController();

  List<String> history = ["Dosa Batter", "Egg", "Sambar Powder"];

  List<String> suggestions = [
    "Chicken Masala",
    "Chilli Sauce",
    "Wheat Bread",
    "Ghee",
    "Mayonnaise",
    "Meat"
  ];

  List<PantryItem> _allItems = [];
  List<PantryItem> _results = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadItems();
    _search.addListener(_onSearchChanged);
  }

  Future<void> _loadItems() async {
    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;

      if (userId == null) {
        setState(() => _loading = false);
        return;
      }

      final items = await PantryService.instance.fetchItems(userId);

      if (!mounted) return;

      setState(() {
        _allItems = items;
        _results = items;
        _loading = false;
      });
    } on FirebaseException catch (e) {
      debugPrint('Search load pantry failed: ${e.code} ${e.message}');
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not load pantry (${e.code})')),
      );
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  void _onSearchChanged() {
    final query = _search.text.toLowerCase();

    setState(() {
      _results = _allItems.where((item) {
        return item.name.toLowerCase().contains(query);
      }).toList();
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isSearching = _search.text.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: MainTabNavigation.shellBackground,
      appBar: AppBar(
        title: const Text("Search"),
        backgroundColor: SearchScreen._primary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => SettingsScreen()),
              );
            },
          )
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 🔍 SEARCH FIELD
            TextField(
              controller: _search,
              decoration: InputDecoration(
                hintText: "Search pantry...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // 🔥 SEARCH RESULTS
            if (isSearching)
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _results.isEmpty
                        ? const Center(child: Text("No items found"))
                        : ListView.builder(
                            itemCount: _results.length,
                            itemBuilder: (_, i) {
                              final item = _results[i];

                              return ListTile(
                                leading: const Icon(Icons.inventory),
                                title: Text(
                                  item.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                subtitle: Text(
                                  item.expiryDate.isEmpty
                                      ? "No expiry"
                                      : item.expiryDate,
                                ),
                                onTap: () {
                                  setState(() {
                                    if (!history.contains(item.name)) {
                                      history.insert(0, item.name);
                                    }
                                  });
                                  Navigator.pop(context);
                                },
                              );
                            },
                          ),
              )

            else ...[
              // 🔥 SUGGESTIONS
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Suggestions",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),

              const SizedBox(height: 10),

              Wrap(
                spacing: 8,
                children: suggestions.map<Widget>((e) {
                  return GestureDetector(
                    onTap: () {
                      _search.text = e;
                    },
                    child: Chip(
                      label: Text(
                        e,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onDeleted: () {},
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 20),

              // 🔥 HISTORY
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text(
                      "History",
                      style: TextStyle(fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() => history.clear());
                    },
                    child: const Text("Clear All"),
                  )
                ],
              ),

              Expanded(
                child: history.isEmpty
                    ? const Center(child: Text("No search history"))
                    : ListView.builder(
                        itemCount: history.length,
                        itemBuilder: (_, i) {
                          return ListTile(
                            leading: const Icon(Icons.history),
                            title: Text(
                              history[i],
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                setState(() {
                                  history.removeAt(i);
                                });
                              },
                            ),
                            onTap: () {
                              _search.text = history[i];
                            },
                          );
                        },
                      ),
              ),
            ]
          ],
        ),
      ),
    );
  }
}