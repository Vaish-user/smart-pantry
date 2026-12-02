import 'package:flutter/material.dart';

import '../navigation/page_transitions.dart';
import 'login_screen.dart';
import 'signup_screen.dart';

class AuthChoiceScreen extends StatelessWidget {
  const AuthChoiceScreen({super.key});

  static const Size _designSize = Size(375, 812);

  static const Color _bgColor = Color(0xFFE6EED9);
  static const Color _primaryGreen = Color(0xFF8FA486);

  static const double _logoLeft = 78;
  static const double _logoTop = 118;
  static const double _logoWidth = 219;
  static const double _logoHeight = 86;

  static const double _cardTop = 505;
  static const double _cardHeight = 307;
  static const double _cardRadius = 36;

  static const double _loginLeft = 72.5;
  static const double _loginTop = 585;
  static const double _loginWidth = 230;
  static const double _loginHeight = 42;

  static const double _createLeft = 72.5;
  static const double _createTop = 645;
  static const double _createWidth = 230;
  static const double _createHeight = 42;

  static const String _logoAsset = 'assets/images/smart_pantry_logo.png';
  static const String _backgroundAsset = 'assets/images/auth_background.png';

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
          Widget hoverButton(Widget child) => MouseRegion(
                cursor: SystemMouseCursors.click,
                child: child,
              );

          return Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  _backgroundAsset,
                  fit: BoxFit.cover,
                  errorBuilder: (_, error, stackTrace) =>
                      const SizedBox.shrink(),
                ),
              ),
              Positioned(
                left: sx(_logoLeft),
                top: sy(_logoTop),
                width: sx(_logoWidth),
                height: sx(_logoHeight),
                child: Image.asset(_logoAsset, fit: BoxFit.contain),
              ),
              Positioned(
                left: 0,
                top: sy(_cardTop),
                width: constraints.maxWidth,
                height: sy(_cardHeight),
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(_cardRadius),
                      topRight: Radius.circular(_cardRadius),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: sx(_loginLeft),
                top: sy(_loginTop),
                width: sx(_loginWidth),
                height: sy(_loginHeight),
                child: hoverButton(
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      mouseCursor: SystemMouseCursors.click,
                      borderRadius: BorderRadius.circular(24),
                      onTap: () {
                        Navigator.of(context).push(
                          fadeSlideRoute<void>(const LoginScreen()),
                        );
                      },
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: _primaryGreen,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: const Center(
                          child: Text(
                            'Login',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: sx(_createLeft),
                top: sy(_createTop),
                width: sx(_createWidth),
                height: sy(_createHeight),
                child: hoverButton(
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      mouseCursor: SystemMouseCursors.click,
                      borderRadius: BorderRadius.circular(24),
                      onTap: () {
                        Navigator.of(context).push(
                          fadeSlideRoute<void>(const SignupScreen()),
                        );
                      },
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: _primaryGreen, width: 1.6),
                        ),
                        child: const Center(
                          child: Text(
                            'Create An Account',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                          ),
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
