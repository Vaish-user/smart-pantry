import 'package:flutter/material.dart';
import '../services/recipe_api_service.dart';

/// Payload passed from previous screen
class RecipeDetailPayload {
  const RecipeDetailPayload({
    required this.title,
    this.recipeId, // 🔥 IMPORTANT
    this.imageUrl,
    this.assetPath,
    this.cookingTimeLabel,
    this.readyInMinutes,
    required this.ingredients,
    this.steps,
  });

  final String title;
  final int? recipeId;
  final String? imageUrl;
  final String? assetPath;
  final String? cookingTimeLabel;
  final int? readyInMinutes;
  final List<String> ingredients;
  final List<String>? steps;
}

class RecipeDetailScreen extends StatefulWidget {
  const RecipeDetailScreen({super.key, required this.payload});

  final RecipeDetailPayload payload;

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  Map<String, dynamic>? _details;
  bool _loading = true;

  static const Color _screenColor = Color(0xFFF8F8F4);
  static const Color _textDark = Color(0xFF2C312B);
  static const Color _textMuted = Color(0xFF4D544A);
  static const Color _headerColor = Color(0xFFB0BEA8);

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  Future<void> _loadDetails() async {
    try {
      if (widget.payload.recipeId == null) {
        setState(() => _loading = false);
        return;
      }

      final data = await RecipeApiService.instance
          .fetchRecipeDetails(widget.payload.recipeId!);

      if (!mounted) return;

      setState(() {
        _details = data;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  String _timeSection() {
    if (_details != null && _details!['readyInMinutes'] != null) {
      return "${_details!['readyInMinutes']} min";
    }

    final mins = widget.payload.readyInMinutes;
    if (mins != null && mins > 0) return "$mins min";

    final label = widget.payload.cookingTimeLabel?.trim();
    if (label != null && label.isNotEmpty && label != '-') return label;

    return '—';
  }

  List<String> _resolvedSteps() {
    var steps = <String>[];
    if (_details != null) {
      steps = RecipeApiService.instance.extractSteps(_details!);
    }
    if (steps.isEmpty) {
      final fromPayload = widget.payload.steps;
      if (fromPayload != null && fromPayload.isNotEmpty) {
        steps = List<String>.from(fromPayload);
      }
    }
    return steps;
  }

  @override
  Widget build(BuildContext context) {
    final ingredients = _details != null
        ? RecipeApiService.instance.extractIngredients(_details!)
        : widget.payload.ingredients;

    final steps = _loading ? const <String>[] : _resolvedSteps();

    return Scaffold(
      backgroundColor: _screenColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            /// HEADER
            Container(
              color: _headerColor,
              padding:
                  const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              child: Row(
                children: [
                  InkWell(
                    onTap: () {
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFBFCCB7),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFF8C9B84),
                          ),
                        ),
                        padding: const EdgeInsets.all(6),
                        child: const Icon(
                          Icons.arrow_back_ios_new,
                          size: 14,
                          color: _textDark,
                        ),
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Recipe',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: _textDark,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),

            /// BODY
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          /// IMAGE
                          SizedBox(
                            height: 220,
                            child: _DetailHeaderImage(
                              imageUrl: widget.payload.imageUrl,
                              assetPath: widget.payload.assetPath,
                            ),
                          ),

                          /// TITLE
                          Padding(
                            padding:
                                const EdgeInsets.fromLTRB(20, 16, 20, 8),
                            child: Text(
                              widget.payload.title,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: _textDark,
                              ),
                            ),
                          ),

                          /// TIME
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 20),
                            child: Row(
                              children: [
                                const Icon(Icons.access_time,
                                    size: 18, color: _textMuted),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    _timeSection(),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: _textMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 20),

                          /// INGREDIENTS
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20),
                            child: Text(
                              'Ingredients',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: _textDark,
                              ),
                            ),
                          ),

                          const SizedBox(height: 8),

                          ...ingredients.map((e) => Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 4),
                                child: Text("• $e",
                                    style: const TextStyle(
                                        fontSize: 13,
                                        color: _textMuted)),
                              )),

                          const SizedBox(height: 20),

                          /// COOKING STEPS (scrolls with page)
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20),
                            child: Text(
                              'Cooking steps',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: _textDark,
                              ),
                            ),
                          ),

                          const SizedBox(height: 10),

                          if (steps.isEmpty)
                            const Padding(
                              padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
                              child: Text(
                                'Instructions not available',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontStyle: FontStyle.italic,
                                  color: _textMuted,
                                ),
                              ),
                            )
                          else
                            Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 0, 20, 8),
                              child: ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: steps.length,
                                separatorBuilder: (context, index) =>
                                    const SizedBox(height: 14),
                                itemBuilder: (context, index) {
                                  final n = index + 1;
                                  final text = steps[index];
                                  return Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      SizedBox(
                                        width: 52,
                                        child: Text(
                                          'Step $n',
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: _textDark,
                                            height: 1.35,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          text,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            height: 1.4,
                                            color: _textMuted,
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),

                          const SizedBox(height: 30),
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

/// IMAGE HANDLER
class _DetailHeaderImage extends StatelessWidget {
  const _DetailHeaderImage({
    this.imageUrl,
    this.assetPath,
  });

  final String? imageUrl;
  final String? assetPath;

  @override
  Widget build(BuildContext context) {
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return Image.network(
        imageUrl!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            const Icon(Icons.restaurant_menu, size: 60),
      );
    }

    if (assetPath != null) {
      return Image.asset(assetPath!, fit: BoxFit.cover);
    }

    return const Icon(Icons.restaurant_menu, size: 60);
  }
}