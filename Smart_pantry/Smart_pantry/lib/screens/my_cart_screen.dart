import 'package:flutter/material.dart';

import 'search_screen.dart';
import 'settings_screen.dart';

class MyCartScreen extends StatelessWidget {
  const MyCartScreen({super.key});

  static const Size _designSize = Size(375, 812);

  static const Color _headerColor = Color(0xFFB0BEA8);
  static const Color _screenColor = Color(0xFFF8F7F3);
  static const Color _searchFill = Color(0xFFDDE6D5);
  static const Color _searchBorder = Color(0xFF74876D);
  static const Color _cardColor = Color(0xFFDCE4D7);
  static const Color _pillColor = Color(0xFFA8B79F);
  static const Color _textDark = Color(0xFF2C312B);
  static const Color _textMuted = Color(0xFF4D544A);
  static const String _darkChocolateAsset =
      'assets/images/wishlist_dark_chocolate.png';
  static const String _instantNoodlesAsset =
      'assets/images/home_bread.png';
  static const String _oatsAsset = 'assets/images/wishlist_oats.png';
  static const String _wheatBreadAsset =
      'assets/images/add_item_wheat_bread.png';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _screenColor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final scaleX = constraints.maxWidth / _designSize.width;
            final scaleY = constraints.maxHeight / _designSize.height;

            double sx(double value) => value * scaleX;
            double sy(double value) => value * scaleY;
            final searchInset = sx(27);
            final cardInset = sx(23);
            final cardGap = sx(20);
            final cardWidth =
                (constraints.maxWidth - (cardInset * 2) - cardGap) / 2;

            void openSearch() {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const SearchScreen(),
                ),
              );
            }

            void openSettings() {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => SettingsScreen(),
                ),
              );
            }

            Widget cartCard({
              required double top,
              required bool alignRight,
              required String title,
              required String subtitle,
              required Widget thumbnail,
            }) {
              return Positioned(
                left: alignRight ? null : cardInset,
                right: alignRight ? cardInset : null,
                top: sy(top),
                width: cardWidth,
                height: sy(100),
                child: _CartItemCard(
                  title: title,
                  subtitle: subtitle,
                  thumbnail: thumbnail,
                ),
              );
            }

return Stack(
              children: [
                Positioned(
                  left: 0,
                  top: 0,
                  right: 0,
                  height: sy(118),
                  child: Container(color: _headerColor),
                ),
                Positioned(
                  left: sx(16),
                  top: sy(10),
                  width: sx(30),
                  height: sy(30),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      mouseCursor: SystemMouseCursors.click,
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFC0CCB7),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFF8C9C82),
                            width: 1,
                          ),
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new,
                          size: 14,
                          color: _textDark,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: sy(16),
                  left: 0,
                  right: 0,
                  child: const Center(
                    child: Text(
                      'My Cart',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: _textDark,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: sx(20),
                  top: sy(15),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      mouseCursor: SystemMouseCursors.click,
                      borderRadius: BorderRadius.circular(16),
                      onTap: openSettings,
                      child: const Padding(
                        padding: EdgeInsets.all(6),
                        child: Icon(
                          Icons.settings_outlined,
                          size: 20,
                          color: _textDark,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: searchInset,
                  right: searchInset,
                  top: sy(55),
                  height: sy(36),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      mouseCursor: SystemMouseCursors.click,
                      borderRadius: BorderRadius.circular(20),
                      onTap: openSearch,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: sx(10)),
                        decoration: BoxDecoration(
                          color: _searchFill,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: _searchBorder, width: 1.4),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.search, size: 18, color: _textDark),
                            SizedBox(width: 8),
                            Text(
                              'Search',
                              style: TextStyle(
                                fontSize: 11,
                                color: _textMuted,
                              ),
                            ),
                            Spacer(),
                            Icon(Icons.mic_none, size: 17, color: _textDark),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: sx(18),
                  top: sy(122),
                  child: const Text(
                    'Save Items to Purchase Later',
                    style: TextStyle(
                      fontSize: 10,
                      color: Color(0xFF6C7268),
                    ),
                  ),
                ),
                cartCard(
                  top: 156,
                  alignRight: false,
                  title: 'Dark\nChocolate\nChips',
                  subtitle: 'Expires in 500',
                  thumbnail: const _CartAssetThumb(
                    assetPath: _darkChocolateAsset,
                    fallback: _DarkChocolateThumb(),
                  ),
                ),
                cartCard(
                  top: 156,
                  alignRight: true,
                  title: 'Instant\nNoodles',
                  subtitle: 'Expires in 24',
                  thumbnail: const _CartAssetThumb(
                    assetPath: _instantNoodlesAsset,
                    fallback: _InstantNoodlesThumb(),
                  ),
                ),
                cartCard(
                  top: 273,
                  alignRight: false,
                  title: 'Oats',
                  subtitle: 'Expires in 26',
                  thumbnail: const _CartAssetThumb(
                    assetPath: _oatsAsset,
                    fallback: _OatsThumb(),
                  ),
                ),
                cartCard(
                  top: 273,
                  alignRight: true,
                  title: 'Wheat\nBread',
                  subtitle: 'Expires in 22',
                  thumbnail: const _CartAssetThumb(
                    assetPath: _wheatBreadAsset,
                    fallback: _WheatBreadThumb(),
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

class _CartItemCard extends StatelessWidget {
  const _CartItemCard({
    required this.title,
    required this.subtitle,
    required this.thumbnail,
  });

  final String title;
  final String subtitle;
  final Widget thumbnail;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: MyCartScreen._cardColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 32,
                  height: 42,
                  child: thumbnail,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            height: 1.05,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: MyCartScreen._textDark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            fontSize: 8.5,
                            color: MyCartScreen._textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const Spacer(),
            GestureDetector(
              onTap: () {},
              child: Container(
                height: 18,
                padding: const EdgeInsets.symmetric(horizontal: 7),
                decoration: BoxDecoration(
                  color: MyCartScreen._pillColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 5,
                      backgroundColor: Color(0xFF7A8B71),
                      child: Icon(
                        Icons.check,
                        size: 7,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Mark as Used',
                      style: TextStyle(
                        fontSize: 7.5,
                        fontWeight: FontWeight.w600,
                        color: MyCartScreen._textDark,
                      ),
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

class _CartAssetThumb extends StatelessWidget {
  const _CartAssetThumb({
    required this.assetPath,
    required this.fallback,
  });

  final String assetPath;
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Image.asset(
        assetPath,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        errorBuilder: (_, error, stackTrace) => fallback,
      ),
    );
  }
}

class _DarkChocolateThumb extends StatelessWidget {
  const _DarkChocolateThumb();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;

        return Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF332A27), Color(0xFF1A1513)],
            ),
            borderRadius: BorderRadius.circular(6),
            boxShadow: const [
              BoxShadow(
                color: Color(0x22000000),
                blurRadius: 4,
                offset: Offset(0, 1),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                left: w * 0.12,
                right: w * 0.12,
                top: h * 0.12,
                child: Container(
                  height: h * 0.16,
                  decoration: BoxDecoration(
                    color: const Color(0xFF8C6B5D),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              Positioned(
                left: w * 0.14,
                right: w * 0.14,
                top: h * 0.18,
                child: Container(
                  height: h * 0.03,
                  color: const Color(0xFFD7C1B4),
                ),
              ),
              Positioned(
                left: w * 0.18,
                right: w * 0.18,
                bottom: h * 0.08,
                child: Container(
                  height: h * 0.16,
                  decoration: BoxDecoration(
                    color: const Color(0xFF4D8E67),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              Positioned(
                left: w * 0.24,
                right: w * 0.24,
                bottom: h * 0.13,
                child: Container(
                  height: h * 0.04,
                  color: const Color(0xFF93C499),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _InstantNoodlesThumb extends StatelessWidget {
  const _InstantNoodlesThumb();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;

        return Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFE07A61), Color(0xFFCD4C36)],
            ),
            borderRadius: BorderRadius.circular(6),
            boxShadow: const [
              BoxShadow(
                color: Color(0x22000000),
                blurRadius: 4,
                offset: Offset(0, 1),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                left: w * 0.1,
                right: w * 0.1,
                top: h * 0.12,
                child: Container(
                  height: h * 0.14,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE4A5),
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
              Positioned(
                left: w * 0.22,
                top: h * 0.34,
                child: Container(
                  width: w * 0.56,
                  height: h * 0.22,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7EFE4),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Container(
                      width: w * 0.3,
                      height: h * 0.08,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE1AF4D),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: w * 0.14,
                right: w * 0.14,
                bottom: h * 0.08,
                child: Container(
                  height: h * 0.08,
                  color: const Color(0xFFECC6B0),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _OatsThumb extends StatelessWidget {
  const _OatsThumb();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;

        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1E4DA8),
            borderRadius: BorderRadius.circular(6),
            boxShadow: const [
              BoxShadow(
                color: Color(0x22000000),
                blurRadius: 4,
                offset: Offset(0, 1),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                left: w * 0.08,
                right: w * 0.08,
                top: h * 0.08,
                child: Container(
                  height: h * 0.12,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3C94B),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              Positioned(
                left: w * 0.12,
                right: w * 0.12,
                top: h * 0.28,
                child: Container(
                  height: h * 0.18,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F2EE),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              Positioned(
                left: w * 0.14,
                right: w * 0.14,
                bottom: h * 0.12,
                child: Container(
                  height: h * 0.12,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2542F),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _WheatBreadThumb extends StatelessWidget {
  const _WheatBreadThumb();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;

        return Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFD89A5F), Color(0xFFB76E38)],
            ),
            borderRadius: BorderRadius.circular(6),
            boxShadow: const [
              BoxShadow(
                color: Color(0x22000000),
                blurRadius: 4,
                offset: Offset(0, 1),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                left: w * 0.12,
                right: w * 0.12,
                top: h * 0.1,
                child: Container(
                  height: h * 0.12,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3C686),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              Positioned(
                left: w * 0.18,
                right: w * 0.18,
                top: h * 0.3,
                child: Column(
                  children: [
                    Container(
                      height: h * 0.14,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0D4A6),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: const Color(0xFFC47E45),
                          width: 1.5,
                        ),
                      ),
                    ),
                    SizedBox(height: h * 0.04),
                    Container(
                      height: h * 0.14,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0D4A6),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: const Color(0xFFC47E45),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: w * 0.14,
                right: w * 0.14,
                bottom: h * 0.08,
                child: Container(
                  height: h * 0.07,
                  color: const Color(0xFFEAC089),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
