import 'package:flutter/material.dart';

import '../navigation/main_tab_navigation.dart';

class ScrambledEggSpaghettiScreen extends StatelessWidget {
  const ScrambledEggSpaghettiScreen({super.key});

  static const Size _designSize = Size(375, 812);
  static const Color _screenColor = Color(0xFFDDE8D3);
  static const Color _cardColor = Color(0xFFD0DEC3);
  static const Color _textDark = Color(0xFF243021);
  static const Color _textMuted = Color(0xFF4D544A);
  static const Color _heartColor = Color(0xFFE43A45);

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

            Widget infoCard({
              required IconData icon,
              required String label,
              required String value,
            }) {
              return Container(
                width: sx(95),
                height: sy(90),
                padding: EdgeInsets.symmetric(
                  horizontal: sx(10),
                  vertical: sy(10),
                ),
                decoration: BoxDecoration(
                  color: _cardColor,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(icon, size: 20, color: _textMuted),
                    Text(
                      label,
                      style: const TextStyle(fontSize: 9, color: _textMuted),
                    ),
                    Text(
                      value,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: _textDark,
                      ),
                    ),
                  ],
                ),
              );
            }

            Widget ingredientCard({
              required String title,
              required String qty,
              required String meta,
              required Widget thumb,
            }) {
              return Container(
                height: sy(78),
                padding: EdgeInsets.symmetric(
                  horizontal: sx(14),
                  vertical: sy(10),
                ),
                decoration: BoxDecoration(
                  color: _cardColor,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    SizedBox(width: sx(44), height: sy(44), child: thumb),
                    SizedBox(width: sx(12)),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _textDark,
                            ),
                          ),
                          SizedBox(height: sy(4)),
                          Row(
                            children: [
                              const Icon(
                                Icons.restaurant_menu,
                                size: 12,
                                color: _textMuted,
                              ),
                              SizedBox(width: sx(4)),
                              Text(
                                qty,
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: _textMuted,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: sy(2)),
                          Text(
                            meta,
                            style: const TextStyle(
                              fontSize: 9,
                              color: _textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: _textDark),
                  ],
                ),
              );
            }

            final bottomBarHeight = 0.0;

            return Stack(
              children: [
                Positioned(
                  left: 0,
                  top: 0,
                  right: 0,
                  bottom: bottomBarHeight,
                  child: SingleChildScrollView(
                    padding: EdgeInsets.only(bottom: sy(16)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: sy(244),
                          width: double.infinity,
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: DecoratedBox(
                                  decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Color(0xFF9A8153),
                                        Color(0xFFCEC5AE),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const Positioned.fill(child: _SpaghettiHeroArt()),
                              Positioned(
                                left: sx(16),
                                top: sy(12),
                                child: _CircleIconButton(
                                  icon: Icons.arrow_back_ios_new,
                                  onTap: () => Navigator.of(context).pop(),
                                ),
                              ),
                              Positioned(
                                right: sx(16),
                                top: sy(12),
                                child: _CircleIconButton(
                                  icon: Icons.favorite,
                                  iconColor: _heartColor,
                                  onTap: () => MainTabNavigation.goToWishlist(),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            sx(14),
                            sy(12),
                            sx(14),
                            0,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Scrambled Egg Spaghetti',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: _textDark,
                                ),
                              ),
                              SizedBox(height: sy(6)),
                              const Text(
                                'Egg Spaghetti Is A Simple, Satisfying Meal Where\nCooked Spaghetti Is Tossed With Scrambled Eggs\nAnd Savory Seasonings.',
                                style: TextStyle(
                                  fontSize: 11,
                                  height: 1.35,
                                  color: _textMuted,
                                ),
                              ),
                              SizedBox(height: sy(16)),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  infoCard(
                                    icon: Icons.timelapse_outlined,
                                    label: 'Cooking Time',
                                    value: '15 - 20 Mins',
                                  ),
                                  infoCard(
                                    icon: Icons.auto_awesome_outlined,
                                    label: 'Difficulty',
                                    value: 'Medium',
                                  ),
                                  infoCard(
                                    icon: Icons.room_service_outlined,
                                    label: 'Serves',
                                    value: '4 People',
                                  ),
                                ],
                              ),
                              SizedBox(height: sy(18)),
                              const Text(
                                'Ingredients(3)',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: _textDark,
                                ),
                              ),
                              SizedBox(height: sy(12)),
                              ingredientCard(
                                title: 'Spaghetti',
                                qty: '250 - 300gms',
                                meta: 'Carbs - Fibre - Protein - Fat',
                                thumb: const _SpaghettiNestThumb(),
                              ),
                              SizedBox(height: sy(12)),
                              ingredientCard(
                                title: 'Egg',
                                qty: '3 - 4 Eggs',
                                meta: 'Protein - Fat - Vitamins',
                                thumb: const _EggsThumb(),
                              ),
                              SizedBox(height: sy(12)),
                              ingredientCard(
                                title: 'Olive Oil',
                                qty: '2-3 Tbl Spoon',
                                meta: 'Fat',
                                thumb: const _OliveOilThumb(),
                              ),
                            ],
                          ),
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

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.icon,
    required this.onTap,
    this.iconColor = ScrambledEggSpaghettiScreen._textDark,
  });

  final IconData icon;
  final VoidCallback onTap;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        mouseCursor: SystemMouseCursors.click,
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 32,
          height: 32,
          decoration: const BoxDecoration(
            color: Color(0xFFF8F6EF),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 18, color: iconColor),
        ),
      ),
    );
  }
}

class _SpaghettiHeroArt extends StatelessWidget {
  const _SpaghettiHeroArt();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          left: -10,
          bottom: 10,
          child: Transform.rotate(
            angle: -0.15,
            child: Container(
              width: 54,
              height: 88,
              decoration: BoxDecoration(
                color: const Color(0xFF9B6541),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
        Positioned(
          left: 18,
          bottom: 52,
          child: Container(
            width: 22,
            height: 22,
            decoration: const BoxDecoration(
              color: Color(0xFFD3B589),
              shape: BoxShape.circle,
            ),
          ),
        ),
        Positioned(
          right: 12,
          top: 16,
          child: Transform.rotate(
            angle: 0.4,
            child: Container(
              width: 6,
              height: 100,
              decoration: BoxDecoration(
                color: const Color(0xFFC3A36D),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
        Center(
          child: Container(
            width: 250,
            height: 250,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFD8D0BE),
              boxShadow: [
                BoxShadow(
                  color: Color(0x22000000),
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Container(
                width: 214,
                height: 214,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFBEC89A),
                ),
                child: CustomPaint(painter: _SpaghettiPlatePainter()),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SpaghettiPlatePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final pastaPaint = Paint()
      ..color = const Color(0xFFE6C76A)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    void drawNoodle(
      double sx,
      double sy,
      double cx1,
      double cy1,
      double cx2,
      double cy2,
      double ex,
      double ey,
    ) {
      final path = Path()
        ..moveTo(size.width * sx, size.height * sy)
        ..cubicTo(
          size.width * cx1,
          size.height * cy1,
          size.width * cx2,
          size.height * cy2,
          size.width * ex,
          size.height * ey,
        );
      canvas.drawPath(path, pastaPaint);
    }

    drawNoodle(0.28, 0.22, 0.48, 0.10, 0.68, 0.16, 0.76, 0.36);
    drawNoodle(0.22, 0.34, 0.40, 0.18, 0.66, 0.28, 0.74, 0.48);
    drawNoodle(0.24, 0.48, 0.40, 0.26, 0.62, 0.42, 0.74, 0.62);
    drawNoodle(0.26, 0.62, 0.44, 0.40, 0.60, 0.58, 0.68, 0.76);
    drawNoodle(0.34, 0.22, 0.52, 0.18, 0.58, 0.40, 0.62, 0.74);
    drawNoodle(0.46, 0.20, 0.56, 0.24, 0.54, 0.58, 0.48, 0.80);
    drawNoodle(0.56, 0.18, 0.66, 0.28, 0.66, 0.58, 0.56, 0.82);

    final eggWhite = Paint()..color = const Color(0xFFF8F5E8);
    final eggYolk = Paint()..color = const Color(0xFFF0B728);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.63, size.height * 0.56),
        width: size.width * 0.34,
        height: size.height * 0.28,
      ),
      eggWhite,
    );
    canvas.drawCircle(
      Offset(size.width * 0.63, size.height * 0.56),
      size.width * 0.06,
      eggYolk,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SpaghettiNestThumb extends StatelessWidget {
  const _SpaghettiNestThumb();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _NestPainter());
  }
}

class _NestPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFE0B448)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < 8; i++) {
      final inset = i * 1.7;
      canvas.drawOval(
        Rect.fromLTWH(
          size.width * 0.14 + inset,
          size.height * 0.18 + inset,
          size.width * 0.66 - inset * 1.3,
          size.height * 0.46 - inset,
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _EggsThumb extends StatelessWidget {
  const _EggsThumb();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: const [
        Positioned(
          left: 2,
          top: 10,
          child: _EggShape(color: Color(0xFFF4E7D6)),
        ),
        Positioned(
          left: 16,
          top: 2,
          child: _EggShape(color: Color(0xFF2E2522)),
        ),
        Positioned(
          left: 22,
          top: 16,
          child: _EggShape(color: Color(0xFFF4E1CC)),
        ),
        Positioned(left: 17, top: 18, child: _YolkShape()),
      ],
    );
  }
}

class _EggShape extends StatelessWidget {
  const _EggShape({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18,
      height: 24,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
      ),
    );
  }
}

class _YolkShape extends StatelessWidget {
  const _YolkShape();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: const BoxDecoration(
        color: Color(0xFFF0A528),
        shape: BoxShape.circle,
      ),
    );
  }
}

class _OliveOilThumb extends StatelessWidget {
  const _OliveOilThumb();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          left: 12,
          top: 0,
          child: Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: const Color(0xFFB98A47),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
        Positioned(
          left: 9,
          top: 8,
          child: Container(
            width: 16,
            height: 28,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFEFC85E), Color(0xFF9B7322)],
              ),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFF7C5B1C)),
            ),
          ),
        ),
        Positioned(
          left: 4,
          top: 22,
          child: Transform.rotate(
            angle: -0.55,
            child: Container(
              width: 34,
              height: 10,
              decoration: BoxDecoration(
                color: const Color(0xFF636C41),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
        Positioned(
          left: 23,
          top: 16,
          child: Transform.rotate(
            angle: 0.45,
            child: Container(
              width: 18,
              height: 8,
              decoration: BoxDecoration(
                color: const Color(0xFF7C8C48),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
