import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'navigation/main_tab_navigation.dart';
import 'navigation/page_transitions.dart';
import 'screens/auth_choice_screen.dart';
import 'screens/login_screen.dart';
import 'services/notification_service.dart';
import 'services/session_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp();
  }
  await SessionService.instance.init();
  final restored = FirebaseAuth.instance.currentUser;
  if (restored != null) {
    await SessionService.instance.setSession(
      userId: restored.uid,
      email: restored.email ?? '',
    );
  }
  NotificationService.openRecipeSuggestionsHandler =
      MainTabNavigation.tryOpenRecipeSuggestions;
  await NotificationService.instance.init();
  await NotificationService.instance.requestPermissions();
  runApp(const SmartPantryApp());
}

/// Root auth driven only by [FirebaseAuth.authStateChanges] (no nested async builders).
class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      initialData: FirebaseAuth.instance.currentUser,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            snapshot.data == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final user = snapshot.data;
        if (user != null) {
          return MainTabNavigation(key: mainTabNavigatorKey);
        }
        return const LoginScreen();
      },
    );
  }
}

class SmartPantryApp extends StatelessWidget {
  const SmartPantryApp({super.key});

  static const _clickCursor =
      WidgetStatePropertyAll<MouseCursor>(SystemMouseCursors.click);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        iconButtonTheme: const IconButtonThemeData(
          style: ButtonStyle(
            mouseCursor: _clickCursor,
          ),
        ),
        textButtonTheme: const TextButtonThemeData(
          style: ButtonStyle(
            mouseCursor: _clickCursor,
          ),
        ),
        elevatedButtonTheme: const ElevatedButtonThemeData(
          style: ButtonStyle(
            mouseCursor: _clickCursor,
          ),
        ),
        outlinedButtonTheme: const OutlinedButtonThemeData(
          style: ButtonStyle(
            mouseCursor: _clickCursor,
          ),
        ),
        switchTheme: const SwitchThemeData(
          mouseCursor: _clickCursor,
        ),
      ),
      builder: (context, child) {
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
            textScaler: const TextScaler.linear(1.08),
          ),
          child: child!,
        );
      },
      home: const _AuthGate(),
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/auth':
            return fadeSlideRoute<void>(const AuthChoiceScreen());
          case '/login':
            return fadeSlideRoute<void>(const LoginScreen());
          default:
            return null;
        }
      },
    );
  }
}
