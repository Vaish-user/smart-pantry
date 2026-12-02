import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/pantry_item.dart';
import '../services/pantry_service.dart';
import '../services/recipe_api_service.dart';
import '../services/session_service.dart';
import 'recipe_detail_screen.dart';
import 'settings_screen.dart';

class RecipeSuggestionsScreen extends StatefulWidget {
  const RecipeSuggestionsScreen({super.key});

  static const Size _designSize = Size(375, 812);
  static const Color _headerColor = Color(0xFFB0BEA8);
  static const Color _screenColor = Color(0xFFF8F8F4);
  static const Color _searchFill = Color(0xFFDDE6D5);
  static const Color _searchBorder = Color(0xFF74876D);
  static const Color _chipSelected = Color(0xFFB0BEA8);
  static const Color _chipBorder = Color(0xFFE2E8DE);
  static const Color _cardColor = Color(0xFFFFFFFF);
  static const Color _textDark = Color(0xFF2C312B);
  static const Color _textMuted = Color(0xFF4D544A);
  static const Color _subtitleGrey = Color(0xFF6B7268);
  static const List<BoxShadow> _cardShadow = [
    BoxShadow(color: Color(0x0D000000), blurRadius: 10, offset: Offset(0, 4)),
  ];
  static const Color _starColor = Color(0xFFF0BE2F);

  static const String _toastWithEggAsset =
      'assets/images/recipe_toast_with_egg.png';
  static const String _vegetableSaladAsset =
      'assets/images/recipe_vegetable_salad.png';
  static const String _mushroomSoupAsset =
      'assets/images/recipe_mushroom_soup.png';
  static const String _sambarIdliAsset = 'assets/images/recipe_sambar_idli.png';
  static const String _puriChannaMasalaAsset =
      'assets/images/recipe_puri_channa_masala.png';
  static const String _ragiDosaAsset = 'assets/images/recipe_ragi_dosa.png';
  static const String _scrambledEggSpaghettiAsset =
      'assets/images/recipe_scrambled_egg_spaghetti.png';

  static const List<_RecipeData> _recipes = [
    _RecipeData(
      recipe: Recipe(
        name: 'Toast With Egg',
        ingredients: ['egg', 'bread', 'butter'],
        time: '10 Mins',
        rating: '4.6',
        category: 'Breakfast',
      ),
      assetPath: _toastWithEggAsset,
    ),
    _RecipeData(
      recipe: Recipe(
        name: 'Vegetable Salad',
        ingredients: ['carrot', 'cucumber', 'onion'],
        time: '20 Mins',
        rating: '4.4',
        category: 'Lunch',
      ),
      assetPath: _vegetableSaladAsset,
    ),
    _RecipeData(
      recipe: Recipe(
        name: 'Mashroom Soup',
        ingredients: ['mushroom', 'onion', 'butter'],
        time: '35 Mins',
        rating: '4.5',
        category: 'Dinner',
      ),
      assetPath: _mushroomSoupAsset,
    ),
    _RecipeData(
      recipe: Recipe(
        name: 'Sambar Idli',
        ingredients: ['rice', 'dal'],
        time: '35-65 Mins',
        rating: '4.5',
        category: 'Breakfast',
      ),
      assetPath: _sambarIdliAsset,
    ),
    _RecipeData(
      recipe: Recipe(
        name: 'Puri Channa Masala',
        ingredients: ['wheat', 'channa', 'salt'],
        time: '45 Mins',
        rating: '4.6',
        category: 'Lunch',
      ),
      assetPath: _puriChannaMasalaAsset,
    ),
    _RecipeData(
      recipe: Recipe(
        name: 'Ragi Dosa',
        ingredients: ['ragi', 'salt'],
        time: '10-15 Mins',
        rating: '4.8',
        category: 'Breakfast',
      ),
      assetPath: _ragiDosaAsset,
    ),
    _RecipeData(
      recipe: Recipe(
        name: 'Scrambled Egg Spaghetti',
        ingredients: ['egg', 'spaghetti', 'butter'],
        time: '15-20 Mins',
        rating: '4.3',
        category: 'Dinner',
      ),
      assetPath: _scrambledEggSpaghettiAsset,
    ),
    _RecipeData(
      recipe: Recipe(
        name: 'Scrambled Egg',
        ingredients: ['egg', 'butter'],
        time: '8-10 Mins',
        rating: '4.5',
        category: 'Breakfast',
      ),
      assetPath: _toastWithEggAsset,
    ),
  ];

  @override
  State<RecipeSuggestionsScreen> createState() =>
      _RecipeSuggestionsScreenState();
}

class _RecipeSuggestionsScreenState extends State<RecipeSuggestionsScreen> {
  static const int _expiringBonus = 5;
  static const int _recentBonus = 3;
  bool _loading = true;
  List<_MatchedRecipe> _suggested = const [];
  List<_ApiRecipeUiData> _apiRecipes = const [];
  List<_ApiRecipeUiData> _searchResults = const [];
  bool _searchLoading = false;
  String _lastSearchSubmitted = '';
  final TextEditingController _searchController = TextEditingController();
  Recipe? _todaySuggestion;
  RecipeDetailPayload? _todaySuggestionPayload;
  String _todaySuggestionLabel = '';
  String? _todaySuggestionImageUrl;
  String _todaySuggestionAssetPath = RecipeSuggestionsScreen._toastWithEggAsset;
  String _selectedCategory = 'Breakfast';
  bool _hasPantryItems = false;

  @override
  void initState() {
    super.initState();
    _loadSuggestions();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _hasSearchActivity =>
      _searchLoading || _lastSearchSubmitted.isNotEmpty;

  Future<void> _runSearchQuery() async {
    final raw = _searchController.text.trim();
    if (raw.isEmpty) {
      if (!mounted) return;
      setState(() {
        _searchResults = const [];
        _lastSearchSubmitted = '';
        _searchLoading = false;
      });
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _searchLoading = true;
      _lastSearchSubmitted = raw;
    });

    try {
      final data = await RecipeApiService.instance.searchRecipes(raw);
      if (!mounted) return;
      setState(() {
        _searchResults = _mapComplexSearchResults(data);
        _searchLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _searchResults = const [];
        _searchLoading = false;
      });
    }
  }

  List<_ApiRecipeUiData> _mapComplexSearchResults(
    List<Map<String, dynamic>> apiData,
  ) {
    const apiCategories = ['Breakfast', 'Lunch', 'Dinner'];
    final mapped = <_ApiRecipeUiData>[];
    for (var i = 0; i < apiData.length; i++) {
      final e = apiData[i];
      final ext = (e['extendedIngredients'] as List?) ?? const [];
      final names = ext
          .map(_ingredientLineFromApi)
          .where((s) => s.isNotEmpty)
          .toList();
      final mins = (e['readyInMinutes'] as num?)?.toInt();
      final likes = (e['aggregateLikes'] as num?)?.toInt();
      final imageRaw = (e['image'] as String?)?.trim() ?? '';
      mapped.add(
        _ApiRecipeUiData(
          title: (e['title'] as String?)?.trim() ?? 'Recipe',
          imageUrl: imageRaw,
          usedCount: 0,
          missedCount: 0,
          category: apiCategories[i % apiCategories.length],
          ingredientNames: names,
          readyInMinutes: mins,
          matchedIngredients: const [],
          score: 0,
          hasExpiringMatch: false,
          recipeId: (e['id'] as num?)?.toInt(),
          aggregateLikes: likes,
        ),
      );
    }
    return _dedupeApiByTitle(mapped);
  }

  String _ratingLabelForApiRecipe(_ApiRecipeUiData recipe) {
    final likes = recipe.aggregateLikes;
    if (likes != null && likes > 0) return '$likes likes';
    return '-';
  }

  String _normalizeIngredient(String input) {
    return input
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  bool _matchesIngredient(String pantryItem, String recipeIngredient) {
    final normalizedPantry = _normalizeIngredient(pantryItem);
    final normalizedRecipe = _normalizeIngredient(recipeIngredient);
    if (normalizedPantry.isEmpty || normalizedRecipe.isEmpty) return false;
    return normalizedPantry.contains(normalizedRecipe) ||
        normalizedRecipe.contains(normalizedPantry) ||
        _fuzzyMatch(normalizedPantry, normalizedRecipe);
  }

  bool _fuzzyMatch(String a, String b) {
    if (a.length < 3 || b.length < 3) return false;
    final wordsA = a.split(' ');
    final wordsB = b.split(' ');
    for (final wa in wordsA) {
      for (final wb in wordsB) {
        if (wa.length > 2 && wb.length > 2) {
          if (wa.startsWith(wb) || wb.startsWith(wa)) {
            return true;
          }
        }
      }
    }
    return false;
  }

  List<String> _matchedIngredients(
    List<String> pantryItems,
    List<String> recipeIngredients,
  ) {
    final matched = <String>[];
    final seenNormalized = <String>{};
    for (final ri in recipeIngredients) {
      for (final pi in pantryItems) {
        if (_matchesIngredient(pi, ri)) {
          final normalized = _normalizeIngredient(pi);
          if (normalized.isNotEmpty && !seenNormalized.contains(normalized)) {
            seenNormalized.add(normalized);
            matched.add(normalized);
          }
          break;
        }
      }
    }
    return matched;
  }

  bool _isExpiringSoon(PantryItem item) => item.status == 'Expiring soon';

  int _scoreFromCounts({
    required int matchedCount,
    required int usedIngredientCount,
    required int missingIngredientCount,
    required int expiringMatchCount,
    required bool hasRecentItem,
  }) {
    var score =
        (matchedCount * 3) + (usedIngredientCount * 2) - (missingIngredientCount);
    score += expiringMatchCount * _expiringBonus;
    if (hasRecentItem) score += _recentBonus;
    return score;
  }

  String _buildIntelligentLabel({
    required List<String> matchedIngredients,
    required bool hasExpiringMatch,
    required int score,
  }) {
    if (matchedIngredients.isEmpty) return '';
    final first = matchedIngredients.first;
    if (hasExpiringMatch) {
      return 'Based on your $first (expiring soon)';
    }
    if (matchedIngredients.length >= 2 && score >= 10) {
      return 'Perfect match based on your ${matchedIngredients[0]} + ${matchedIngredients[1]}';
    }
    return 'Partially based on your $first';
  }

  _TodaySuggestionData? _pickTodaySuggestion(
    List<_MatchedRecipe> suggested,
    List<_ApiRecipeUiData> apiRecipes,
  ) {
    final candidates = <_TodaySuggestionData>[
      ...suggested.map(
        (entry) => _TodaySuggestionData(
          recipe: entry.data.recipe,
          payload: RecipeDetailPayload(
            title: entry.data.recipe.name,
            assetPath: entry.data.assetPath,
            cookingTimeLabel: entry.data.recipe.time,
            ingredients: entry.data.recipe.ingredients,
          ),
          imageUrl: null,
          assetPath: entry.data.assetPath,
          label: _buildIntelligentLabel(
            matchedIngredients: entry.matchedIngredients,
            hasExpiringMatch: entry.hasExpiringMatch,
            score: entry.score,
          ),
          hasExpiringMatch: entry.hasExpiringMatch,
          score: entry.score,
          matchedCount: entry.matchedIngredients.length,
        ),
      ),
      ...apiRecipes.map(
        (entry) => _TodaySuggestionData(
          recipe: Recipe(
            name: entry.title,
            ingredients: entry.ingredientNames,
            time: entry.readyInMinutes != null ? '${entry.readyInMinutes} min' : '-',
            rating: '-',
            category: entry.category,
          ),
          payload: RecipeDetailPayload(
            title: entry.title,
            imageUrl: entry.imageUrl.isEmpty ? null : entry.imageUrl,
            assetPath: RecipeSuggestionsScreen._toastWithEggAsset,
            readyInMinutes: entry.readyInMinutes,
            ingredients: entry.ingredientNames,
          ),
          imageUrl: entry.imageUrl.isEmpty ? null : entry.imageUrl,
          assetPath: RecipeSuggestionsScreen._toastWithEggAsset,
          label: _buildIntelligentLabel(
            matchedIngredients: entry.matchedIngredients,
            hasExpiringMatch: entry.hasExpiringMatch,
            score: entry.score,
          ),
          hasExpiringMatch: entry.hasExpiringMatch,
          score: entry.score,
          matchedCount: entry.matchedIngredients.length,
        ),
      ),
    ];
    if (candidates.isEmpty) return null;

    int compareCandidates(_TodaySuggestionData a, _TodaySuggestionData b) {
      if (a.hasExpiringMatch != b.hasExpiringMatch) {
        return a.hasExpiringMatch ? -1 : 1;
      }
      final scoreDiff = b.score.compareTo(a.score);
      if (scoreDiff != 0) return scoreDiff;
      return b.matchedCount.compareTo(a.matchedCount);
    }

    candidates.sort(compareCandidates);
    return candidates.first;
  }

  Future<void> _loadSuggestions() async {
    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null || userId.isEmpty) {
        if (!mounted) return;
        setState(() {
          _loading = false;
          _hasPantryItems = false;
          _suggested = const [];
          _apiRecipes = const [];
          _todaySuggestion = null;
          _todaySuggestionPayload = null;
          _todaySuggestionLabel = '';
          _todaySuggestionImageUrl = null;
        });
        return;
      }

      final items = await PantryService.instance.fetchItems(userId);
      final pantryNames = items
          .map((e) => e.name.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      final recentPantryNormalized = items
          .take(3)
          .map((e) => _normalizeIngredient(e.name))
          .where((e) => e.isNotEmpty)
          .toSet();

      final hasPantryItems = pantryNames.isNotEmpty;
      final suggested = <_MatchedRecipe>[];
      for (final item in RecipeSuggestionsScreen._recipes) {
        if (item.recipe.ingredients.isEmpty) continue;
        final matchedIngredients = _matchedIngredients(
          pantryNames,
          item.recipe.ingredients,
        );
        final matched = matchedIngredients.length;
        final total = item.recipe.ingredients.length;
        if (matched > 0) {
          final expiringMatched = items.where((pantry) {
            if (!_isExpiringSoon(pantry)) return false;
            return item.recipe.ingredients.any(
              (ri) => _matchesIngredient(pantry.name, ri),
            );
          }).toList();
          final hasRecentItem = item.recipe.ingredients.any(
            (ri) => recentPantryNormalized.contains(_normalizeIngredient(ri)),
          );
          final score = _scoreFromCounts(
            matchedCount: matched,
            usedIngredientCount: matched,
            missingIngredientCount: total - matched,
            expiringMatchCount: expiringMatched.length,
            hasRecentItem: hasRecentItem,
          );
          suggested.add(
            _MatchedRecipe(
              data: item,
              matched: matched,
              total: total,
              matchedIngredients: matchedIngredients,
              score: score,
              hasExpiringMatch: expiringMatched.isNotEmpty,
            ),
          );
        }
      }
      suggested.sort((a, b) => b.score.compareTo(a.score));

      List<_ApiRecipeUiData> apiMapped;
      try {
        final apiData = await RecipeApiService.instance
            .fetchRecipesByIngredients(pantryNames);
        apiMapped = _mapApiRecipes(apiData, items, recentPantryNormalized);
        apiMapped = _dedupeApiByTitle(apiMapped);
        apiMapped = _apiRecipesExcludingLocalTitles(apiMapped, suggested);
        apiMapped.sort((a, b) => b.score.compareTo(a.score));
      } catch (_) {
        apiMapped = [];
      }

      if (!mounted) return;
      final today = _pickTodaySuggestion(suggested, apiMapped);
      setState(() {
        _loading = false;
        _hasPantryItems = hasPantryItems;
        _suggested = suggested;
        _apiRecipes = apiMapped;
        _todaySuggestion = today?.recipe;
        _todaySuggestionPayload = today?.payload;
        _todaySuggestionLabel = today?.label ?? '';
        _todaySuggestionImageUrl = today?.imageUrl;
        _todaySuggestionAssetPath =
            today?.assetPath ?? RecipeSuggestionsScreen._toastWithEggAsset;
      });
    } on FirebaseException catch (e) {
      debugPrint('Recipe suggestions load failed: ${e.code} ${e.message}');
      if (!mounted) return;
      setState(() {
        _loading = false;
        _hasPantryItems = false;
        _suggested = const [];
        _apiRecipes = const [];
        _todaySuggestion = null;
        _todaySuggestionPayload = null;
        _todaySuggestionLabel = '';
        _todaySuggestionImageUrl = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not load pantry (${e.code})')),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _hasPantryItems = false;
        _suggested = const [];
        _apiRecipes = const [];
        _todaySuggestion = null;
        _todaySuggestionPayload = null;
        _todaySuggestionLabel = '';
        _todaySuggestionImageUrl = null;
      });
    }
  }

  List<_ApiRecipeUiData> _mapApiRecipes(
    List<Map<String, dynamic>> apiData,
    List<PantryItem> pantryItems,
    Set<String> recentPantryNormalized,
  ) {
    const apiCategories = ['Breakfast', 'Lunch', 'Dinner'];
    final mapped = <_ApiRecipeUiData>[];
    for (var i = 0; i < apiData.length; i++) {
      final e = apiData[i];
      final used = (e['usedIngredients'] as List?) ?? const [];
      final missed = (e['missedIngredients'] as List?) ?? const [];
      final names = <String>[
        ...used.map(_ingredientLineFromApi).where((s) => s.isNotEmpty),
        ...missed.map(_ingredientLineFromApi).where((s) => s.isNotEmpty),
      ];
      final matchedIngredients = _matchedIngredients(
        pantryItems.map((item) => item.name).toList(),
        names,
      );
      final expiringMatchCount = pantryItems.where((pantry) {
        if (!_isExpiringSoon(pantry)) return false;
        return names.any((n) => _matchesIngredient(pantry.name, n));
      }).length;
      final hasRecentItem = names.any(
        (n) => recentPantryNormalized.contains(_normalizeIngredient(n)),
      );
      final usedCount = (e['usedIngredientCount'] as num?)?.toInt() ?? 0;
      final missedCount = (e['missedIngredientCount'] as num?)?.toInt() ?? 0;
      final score = _scoreFromCounts(
        matchedCount: matchedIngredients.length,
        usedIngredientCount: usedCount,
        missingIngredientCount: missedCount,
        expiringMatchCount: expiringMatchCount,
        hasRecentItem: hasRecentItem,
      );
      mapped.add(
        _ApiRecipeUiData(
          title: (e['title'] as String?)?.trim() ?? 'Recipe',
          imageUrl: (e['image'] as String?)?.trim() ?? '',
          usedCount: usedCount,
          missedCount: missedCount,
          category: apiCategories[i % apiCategories.length],
          ingredientNames: names,
          readyInMinutes: (e['readyInMinutes'] as num?)?.toInt(),
          matchedIngredients: matchedIngredients,
          score: score,
          hasExpiringMatch: expiringMatchCount > 0,
          recipeId: (e['id'] as num?)?.toInt(),
          aggregateLikes: (e['aggregateLikes'] as num?)?.toInt(),
        ),
      );
    }
    return mapped;
  }

  static List<_ApiRecipeUiData> _dedupeApiByTitle(List<_ApiRecipeUiData> api) {
    final seen = <String>{};
    final out = <_ApiRecipeUiData>[];
    for (final recipe in api) {
      final key = recipe.title.toLowerCase().trim();
      if (key.isEmpty || seen.contains(key)) continue;
      seen.add(key);
      out.add(recipe);
    }
    return out;
  }

  static List<_ApiRecipeUiData> _apiRecipesExcludingLocalTitles(
    List<_ApiRecipeUiData> api,
    List<_MatchedRecipe> local,
  ) {
    final localTitles = local
        .map((e) => e.data.recipe.name.toLowerCase().trim())
        .where((e) => e.isNotEmpty)
        .toSet();
    return api
        .where((e) => !localTitles.contains(e.title.toLowerCase().trim()))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RecipeSuggestionsScreen._screenColor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final scaleX =
                constraints.maxWidth / RecipeSuggestionsScreen._designSize.width;
            final scaleY =
                constraints.maxHeight / RecipeSuggestionsScreen._designSize.height;
            double sx(double value) => value * scaleX;
            double sy(double value) => value * scaleY;

            void openSettings() {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => SettingsScreen()),
              );
            }

            void openRecipeDetail(RecipeDetailPayload payload) {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => RecipeDetailScreen(payload: payload),
                ),
              );
            }

            Widget filterChip(String label) {
              final selected = _selectedCategory == label;
              return Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  splashColor:
                      RecipeSuggestionsScreen._textDark.withValues(alpha: 0.06),
                  highlightColor:
                      RecipeSuggestionsScreen._textDark.withValues(alpha: 0.04),
                  onTap: () => setState(() => _selectedCategory = label),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOutCubic,
                    padding: EdgeInsets.symmetric(
                      horizontal: sx(12),
                      vertical: sy(10),
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? RecipeSuggestionsScreen._chipSelected
                          : RecipeSuggestionsScreen._cardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: selected
                            ? RecipeSuggestionsScreen._chipSelected
                            : RecipeSuggestionsScreen._chipBorder,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                        color: RecipeSuggestionsScreen._textDark,
                      ),
                    ),
                  ),
                ),
              );
            }

            final filteredSuggested = _suggested
                .where((e) => e.data.recipe.category == _selectedCategory)
                .toList();
            final filteredApi = _apiRecipes
                .where((e) => e.category == _selectedCategory)
                .toList();
            final cookNowSuggested = filteredSuggested
                .where((e) => e.hasExpiringMatch)
                .toList();
            final recommendedSuggested = filteredSuggested
                .where((e) => !e.hasExpiringMatch)
                .toList();
            final recommendedApi = filteredApi
                .where((e) => e.score >= 10)
                .toList();
            final exploreApi = filteredApi
                .where((e) => e.score < 10)
                .toList();

            return Stack(
              children: [
                Positioned.fill(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(16, sy(124), 16, sy(24)),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(child: filterChip('Breakfast')),
                            SizedBox(width: sx(10)),
                            Expanded(child: filterChip('Lunch')),
                            SizedBox(width: sx(10)),
                            Expanded(child: filterChip('Dinner')),
                          ],
                        ),
                        SizedBox(height: sy(12)),
                        if (_hasSearchActivity) ...[
                          Padding(
                            padding: EdgeInsets.only(bottom: sy(8)),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Search Results',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF2C312B),
                                    ),
                                  ),
                                  if (_lastSearchSubmitted.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 2),
                                      child: Text(
                                        '“$_lastSearchSubmitted”',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: RecipeSuggestionsScreen
                                              ._subtitleGrey,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          if (_searchLoading)
                            Padding(
                              padding: EdgeInsets.only(bottom: sy(12)),
                              child: Center(
                                child: SizedBox(
                                  width: 28,
                                  height: 28,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.4,
                                    color: RecipeSuggestionsScreen
                                        ._chipSelected,
                                  ),
                                ),
                              ),
                            ),
                          ..._searchResults.map(
                            (recipe) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: _RecipeCard(
                                width: constraints.maxWidth - 32,
                                minHeight: sy(88),
                                title: recipe.title,
                                duration: recipe.readyInMinutes != null
                                    ? '${recipe.readyInMinutes} min'
                                    : '-',
                                rating: _ratingLabelForApiRecipe(recipe),
                                imageUrl: recipe.imageUrl,
                                assetPath:
                                    RecipeSuggestionsScreen._toastWithEggAsset,
                                smartLabel: 'From your search',
                                onTap: () => openRecipeDetail(
                                  RecipeDetailPayload(
                                    title: recipe.title,
                                    recipeId: recipe.recipeId,
                                    imageUrl: recipe.imageUrl.isEmpty
                                        ? null
                                        : recipe.imageUrl,
                                    assetPath:
                                        RecipeSuggestionsScreen._toastWithEggAsset,
                                    readyInMinutes: recipe.readyInMinutes,
                                    ingredients: recipe.ingredientNames,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (!_searchLoading &&
                              _lastSearchSubmitted.isNotEmpty &&
                              _searchResults.isEmpty)
                            Padding(
                              padding: EdgeInsets.only(bottom: sy(16)),
                              child: const Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  'No recipes found — try different words',
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: RecipeSuggestionsScreen._subtitleGrey,
                                  ),
                                ),
                              ),
                            ),
                        ],
                        if (_loading)
                          Padding(
                            padding: EdgeInsets.only(top: sy(36)),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: RecipeSuggestionsScreen._chipSelected,
                              ),
                            ),
                          )
                        else if (!_hasPantryItems && !_hasSearchActivity)
                          Padding(
                            padding: EdgeInsets.only(top: sy(32)),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Column(
                                children: [
                                  Icon(
                                    Icons.kitchen_outlined,
                                    size: 48,
                                    color: Color(0xFF6B7268),
                                  ),
                                  SizedBox(height: 12),
                                  Text(
                                    'Your pantry is empty',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF2C312B),
                                    ),
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    'Add items to get recipe recommendations',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF6B7268),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else if (filteredSuggested.isEmpty && filteredApi.isEmpty)
                          Padding(
                            padding: EdgeInsets.only(top: sy(32)),
                            child: Text(
                              _suggested.isEmpty && _apiRecipes.isEmpty
                                  ? 'Try adding more pantry items'
                                  : 'No recipes in this category',
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 13,
                                color: RecipeSuggestionsScreen._subtitleGrey,
                              ),
                            ),
                          )
                        else ...[
                          Padding(
                            padding: EdgeInsets.only(top: sy(4), bottom: sy(8)),
                            child: const Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                '🍳 Cook Today',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF2C312B),
                                ),
                              ),
                            ),
                          ),
                          if (_todaySuggestion == null || _todaySuggestionPayload == null)
                            Padding(
                              padding: EdgeInsets.only(bottom: sy(8)),
                              child: const Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  'Add more pantry items to get suggestions',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: RecipeSuggestionsScreen._subtitleGrey,
                                  ),
                                ),
                              ),
                            )
                          else
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: _RecipeCard(
                                width: constraints.maxWidth - 32,
                                minHeight: sy(88),
                                title: _todaySuggestion!.name,
                                duration: _todaySuggestion!.time,
                                rating: _todaySuggestion!.rating,
                                imageUrl: _todaySuggestionImageUrl,
                                assetPath: _todaySuggestionAssetPath,
                                smartLabel: _todaySuggestionLabel,
                                actionLabel: 'Cook Now',
                                onTap: () => openRecipeDetail(_todaySuggestionPayload!),
                              ),
                            ),
                          if (cookNowSuggested.isNotEmpty) ...[
                            Padding(
                              padding:
                                  EdgeInsets.only(top: sy(4), bottom: sy(8)),
                              child: const Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  '🔥 Cook Now (Expiring Items)',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF2C312B),
                                  ),
                                ),
                              ),
                            ),
                            ...cookNowSuggested.map(
                              (entry) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: _RecipeCard(
                                  width: constraints.maxWidth - 32,
                                  minHeight: sy(88),
                                  title: entry.data.recipe.name,
                                  duration: entry.data.recipe.time,
                                  rating: entry.data.recipe.rating,
                                  assetPath: entry.data.assetPath,
                                  smartLabel: _buildIntelligentLabel(
                                    matchedIngredients: entry.matchedIngredients,
                                    hasExpiringMatch: entry.hasExpiringMatch,
                                    score: entry.score,
                                  ),
                                  onTap: () => openRecipeDetail(
                                    RecipeDetailPayload(
                                      title: entry.data.recipe.name,
                                      assetPath: entry.data.assetPath,
                                      cookingTimeLabel: entry.data.recipe.time,
                                      ingredients: entry.data.recipe.ingredients,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                          if (recommendedSuggested.isNotEmpty ||
                              recommendedApi.isNotEmpty) ...[
                            if (cookNowSuggested.isNotEmpty)
                              SizedBox(height: sy(8)),
                            Padding(
                              padding: EdgeInsets.only(
                                top: cookNowSuggested.isEmpty ? sy(4) : 0,
                                bottom: sy(8),
                              ),
                              child: const Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  '⭐ Recommended For You',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF2C312B),
                                  ),
                                ),
                              ),
                            ),
                            ...recommendedSuggested.map(
                              (entry) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: _RecipeCard(
                                  width: constraints.maxWidth - 32,
                                  minHeight: sy(88),
                                  title: entry.data.recipe.name,
                                  duration: entry.data.recipe.time,
                                  rating: entry.data.recipe.rating,
                                  assetPath: entry.data.assetPath,
                                  smartLabel: _buildIntelligentLabel(
                                    matchedIngredients: entry.matchedIngredients,
                                    hasExpiringMatch: entry.hasExpiringMatch,
                                    score: entry.score,
                                  ),
                                  onTap: () => openRecipeDetail(
                                    RecipeDetailPayload(
                                      title: entry.data.recipe.name,
                                      assetPath: entry.data.assetPath,
                                      cookingTimeLabel: entry.data.recipe.time,
                                      ingredients: entry.data.recipe.ingredients,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            ...recommendedApi.map(
                              (recipe) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: _RecipeCard(
                                  width: constraints.maxWidth - 32,
                                  minHeight: sy(88),
                                  title: recipe.title,
                                  duration: recipe.readyInMinutes != null
                                      ? '${recipe.readyInMinutes} min'
                                      : '-',
                                  rating: _ratingLabelForApiRecipe(recipe),
                                  imageUrl: recipe.imageUrl,
                                  assetPath:
                                      RecipeSuggestionsScreen._toastWithEggAsset,
                                  smartLabel: _buildIntelligentLabel(
                                    matchedIngredients: recipe.matchedIngredients,
                                    hasExpiringMatch: recipe.hasExpiringMatch,
                                    score: recipe.score,
                                  ),
                                  secondaryLabel:
                                      'Missing ${recipe.missedCount} ingredients',
                                  onTap: () => openRecipeDetail(
                                    RecipeDetailPayload(
                                      title: recipe.title,
                                      recipeId: recipe.recipeId,
                                      imageUrl: recipe.imageUrl.isEmpty
                                          ? null
                                          : recipe.imageUrl,
                                      assetPath:
                                          RecipeSuggestionsScreen._toastWithEggAsset,
                                      readyInMinutes: recipe.readyInMinutes,
                                      ingredients: recipe.ingredientNames,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                          if (exploreApi.isNotEmpty) ...[
                            if (cookNowSuggested.isNotEmpty ||
                                recommendedSuggested.isNotEmpty ||
                                recommendedApi.isNotEmpty)
                              SizedBox(height: sy(8)),
                            Padding(
                              padding: EdgeInsets.only(
                                top: cookNowSuggested.isEmpty &&
                                        recommendedSuggested.isEmpty &&
                                        recommendedApi.isEmpty
                                    ? sy(4)
                                    : 0,
                                bottom: sy(8),
                              ),
                              child: const Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  '🌍 Explore More Recipes',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF2C312B),
                                  ),
                                ),
                              ),
                            ),
                            ...exploreApi.map(
                              (recipe) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: _RecipeCard(
                                  width: constraints.maxWidth - 32,
                                  minHeight: sy(88),
                                  title: recipe.title,
                                  duration: recipe.readyInMinutes != null
                                      ? '${recipe.readyInMinutes} min'
                                      : '-',
                                  rating: _ratingLabelForApiRecipe(recipe),
                                  imageUrl: recipe.imageUrl,
                                  assetPath:
                                      RecipeSuggestionsScreen._toastWithEggAsset,
                                  smartLabel: _buildIntelligentLabel(
                                    matchedIngredients: recipe.matchedIngredients,
                                    hasExpiringMatch: recipe.hasExpiringMatch,
                                    score: recipe.score,
                                  ),
                                  secondaryLabel:
                                      'Missing ${recipe.missedCount} ingredients',
                                  onTap: () => openRecipeDetail(
                                    RecipeDetailPayload(
                                      title: recipe.title,
                                      recipeId: recipe.recipeId,
                                      imageUrl: recipe.imageUrl.isEmpty
                                          ? null
                                          : recipe.imageUrl,
                                      assetPath:
                                          RecipeSuggestionsScreen._toastWithEggAsset,
                                      readyInMinutes: recipe.readyInMinutes,
                                      ingredients: recipe.ingredientNames,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  top: 0,
                  right: 0,
                  height: sy(120),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: RecipeSuggestionsScreen._headerColor,
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x22000000),
                          blurRadius: 16,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: sx(17),
                  top: sy(12),
                  width: sx(30),
                  height: sy(30),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFBFCCB7),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFF8C9B84),
                          ),
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new,
                          size: 14,
                          color: RecipeSuggestionsScreen._textDark,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: sy(17),
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: sx(48)),
                      child: Text(
                        'All Recipes',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: RecipeSuggestionsScreen._textDark,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: sx(18),
                  top: sy(15),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: openSettings,
                      child: const Padding(
                        padding: EdgeInsets.all(6),
                        child: Icon(
                          Icons.settings_outlined,
                          size: 20,
                          color: RecipeSuggestionsScreen._textDark,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: sx(44),
                  top: sy(54),
                  right: sx(18),
                  height: sy(40),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: RecipeSuggestionsScreen._searchFill,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: RecipeSuggestionsScreen._searchBorder,
                        width: 1.4,
                      ),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.chat_bubble_outline,
                          size: 17,
                          color: RecipeSuggestionsScreen._textDark,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            textInputAction: TextInputAction.search,
                            onSubmitted: (_) => _runSearchQuery(),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: RecipeSuggestionsScreen._textDark,
                            ),
                            cursorColor: RecipeSuggestionsScreen._textDark,
                            decoration: InputDecoration(
                              isDense: true,
                              filled: false,
                              border: InputBorder.none,
                              hintText:
                                  'Try “spicy chicken”, “healthy breakfast”…',
                              hintStyle: TextStyle(
                                fontSize: 11.5,
                                color: RecipeSuggestionsScreen._subtitleGrey
                                    .withValues(alpha: 0.95),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: sx(4),
                                vertical: sy(8),
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 38,
                            minHeight: 38,
                          ),
                          tooltip: 'Search recipes',
                          icon: const Icon(
                            Icons.send_rounded,
                            size: 18,
                            color: RecipeSuggestionsScreen._textDark,
                          ),
                          onPressed: _runSearchQuery,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _RecipeCard extends StatelessWidget {
  const _RecipeCard({
    required this.width,
    required this.minHeight,
    required this.title,
    required this.duration,
    required this.rating,
    required this.assetPath,
    this.smartLabel,
    required this.onTap,
    this.imageUrl,
    this.secondaryLabel,
    this.actionLabel,
  });

  final double width;
  final double minHeight;
  final String title;
  final String duration;
  final String rating;
  final String assetPath;
  final String? smartLabel;
  final VoidCallback onTap;
  final String? imageUrl;
  final String? secondaryLabel;
  final String? actionLabel;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          width: width,
          constraints: BoxConstraints(minHeight: minHeight),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: RecipeSuggestionsScreen._cardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: RecipeSuggestionsScreen._cardShadow,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 92,
                  height: 92,
                  child: _RecipeAssetThumb(
                    imageUrl: imageUrl,
                    assetPath: assetPath,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: RecipeSuggestionsScreen._textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.access_time,
                          size: 14,
                          color: RecipeSuggestionsScreen._subtitleGrey,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            duration,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: RecipeSuggestionsScreen._subtitleGrey,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 16,
                          color: RecipeSuggestionsScreen._starColor,
                        ),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            rating,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: RecipeSuggestionsScreen._subtitleGrey,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    if (smartLabel != null && smartLabel!.isNotEmpty)
                      Text(
                        smartLabel!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: RecipeSuggestionsScreen._subtitleGrey,
                        ),
                      ),
                    if (secondaryLabel != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        secondaryLabel!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: RecipeSuggestionsScreen._subtitleGrey,
                        ),
                      ),
                    ],
                    if (actionLabel != null) ...[
                      const SizedBox(height: 6),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: RecipeSuggestionsScreen._chipSelected,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            actionLabel!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: RecipeSuggestionsScreen._textDark,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.chevron_right_rounded,
                size: 22,
                color: RecipeSuggestionsScreen._textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecipeImageError extends StatelessWidget {
  const _RecipeImageError();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFFEDF0EC),
      child: Center(
        child: Icon(
          Icons.restaurant_menu_rounded,
          size: 28,
          color: RecipeSuggestionsScreen._subtitleGrey.withValues(alpha: 0.85),
        ),
      ),
    );
  }
}

class _RecipeAssetThumb extends StatelessWidget {
  const _RecipeAssetThumb({this.imageUrl, required this.assetPath});

  final String? imageUrl;
  final String assetPath;

  @override
  Widget build(BuildContext context) {
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return Image.network(
        imageUrl!,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.high,
        errorBuilder: (_, _, _) => const _RecipeImageError(),
      );
    }
    return Image.asset(
      assetPath,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      filterQuality: FilterQuality.high,
      errorBuilder: (_, _, _) => const _RecipeImageError(),
    );
  }
}

class Recipe {
  const Recipe({
    required this.name,
    required this.ingredients,
    required this.time,
    required this.rating,
    required this.category,
  });

  final String name;
  final List<String> ingredients;
  final String time;
  final String rating;
  final String category;
}

class _RecipeData {
  const _RecipeData({required this.recipe, required this.assetPath});

  final Recipe recipe;
  final String assetPath;
}

class _MatchedRecipe {
  const _MatchedRecipe({
    required this.data,
    required this.matched,
    required this.total,
    required this.matchedIngredients,
    required this.score,
    required this.hasExpiringMatch,
  });

  final _RecipeData data;
  final int matched;
  final int total;
  final List<String> matchedIngredients;
  final int score;
  final bool hasExpiringMatch;
}

class _ApiRecipeUiData {
  const _ApiRecipeUiData({
    required this.title,
    required this.imageUrl,
    required this.usedCount,
    required this.missedCount,
    required this.category,
    required this.ingredientNames,
    this.readyInMinutes,
    this.matchedIngredients = const [],
    this.score = 0,
    this.hasExpiringMatch = false,
    this.recipeId,
    this.aggregateLikes,
  });

  final String title;
  final String imageUrl;
  final int usedCount;
  final int missedCount;
  final String category;
  final List<String> ingredientNames;
  final int? readyInMinutes;
  final List<String> matchedIngredients;
  final int score;
  final bool hasExpiringMatch;
  final int? recipeId;
  final int? aggregateLikes;
}

class _TodaySuggestionData {
  const _TodaySuggestionData({
    required this.recipe,
    required this.payload,
    required this.imageUrl,
    required this.assetPath,
    required this.label,
    required this.hasExpiringMatch,
    required this.score,
    required this.matchedCount,
  });

  final Recipe recipe;
  final RecipeDetailPayload payload;
  final String? imageUrl;
  final String assetPath;
  final String label;
  final bool hasExpiringMatch;
  final int score;
  final int matchedCount;
}

String _ingredientLineFromApi(dynamic raw) {
  if (raw is! Map) return '';
  final m = Map<String, dynamic>.from(raw);
  final original = (m['original'] as String?)?.trim();
  if (original != null && original.isNotEmpty) return original;
  final name = (m['name'] as String?)?.trim();
  if (name != null && name.isNotEmpty) return name;
  return '';
}
