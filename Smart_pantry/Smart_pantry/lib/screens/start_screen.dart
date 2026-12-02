import 'package:flutter/material.dart';

class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  static const Size _designSize = Size(375, 812);
  static const Color _bgColor = Color(0xFF98B094);

  static const Color _arrowButtonColor = Color(0xFF000000);
  static const Color _arrowIconColor = Color(0xFFFFFFFF);

  static const double _logoLeft = 88;
  static const double _logoTop = 366;
  static const double _logoWidth = 199;
  static const double _logoHeight = 79;

  static const double _buttonLeft = 289.727;
  static const double _buttonBottom = 46;
  static const double _buttonSize = 45;

  static const String _logoAsset = 'assets/images/smart_pantry_logo.png';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final scaleX = constraints.maxWidth / _designSize.width;
          final scaleY = constraints.maxHeight / _designSize.height;

          double sx(double v) => v * scaleX;
          double sy(double v) => v * scaleY;

          return Stack(
            children: [
              Positioned(
                left: sx(_logoLeft),
                top: sy(_logoTop),
                width: sx(_logoWidth),
                height: sy(_logoHeight),
                child: Image.asset(_logoAsset, fit: BoxFit.contain),
              ),
              Positioned(
                left: sx(_buttonLeft),
                bottom: sy(_buttonBottom),
                width: sx(_buttonSize),
                height: sx(_buttonSize),
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    mouseCursor: SystemMouseCursors.click,
                    customBorder: const CircleBorder(),
                    splashColor: Colors.transparent,
                    highlightColor: Colors.transparent,
                    onTap: () => Navigator.of(context).pushNamed('/auth'),
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        color: _arrowButtonColor,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.arrow_forward,
                          color: _arrowIconColor,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
