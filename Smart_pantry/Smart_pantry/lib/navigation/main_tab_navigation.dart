import 'package:flutter/material.dart';

import '../screens/add_items_screen.dart';
import '../screens/home_screen.dart';
import '../screens/my_wishlist_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/recipe_suggestions_screen.dart';
import '../screens/scanner_screen.dart';
import '../services/notification_service.dart';
import 'page_transitions.dart';

class _PantryReloadBus extends ChangeNotifier {
  void ping() => notifyListeners();
}

/// Single [GlobalKey] for the shell; used after login and for static tab switches.
final GlobalKey<MainTabNavigationState> mainTabNavigatorKey =
    GlobalKey<MainTabNavigationState>();

/// Central shell: one [Scaffold], persistent [BottomNavigationBar], per-tab
/// [Navigator] so pushes (Search, Recipes, …) keep the bar visible.
class MainTabNavigation extends StatefulWidget {
  const MainTabNavigation({super.key});

  static const Color shellBackground = Color(0xFFE7EEDB);
  static const Color navBarColor = Color(0xFFD6DFCC);
  static const Color navSelected = Color(0xFF5D7059);
  static const Color navUnselected = Color(0xFF8A957E);

  /// After login / bootstrap: replace stack with this shell.
  static void openHome(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      fadeSlideRoute<void>(
        MainTabNavigation(key: mainTabNavigatorKey),
      ),
      (_) => false,
    );
  }

  /// Opens the scanner on the **current tab’s** nested navigator when possible.
  static Future<void> openScanner(BuildContext context) {
    final nav = Navigator.maybeOf(context, rootNavigator: false) ??
        Navigator.of(context);
    return nav
        .push<void>(fadeSlideRoute<void>(const ScannerScreen()))
        .then((_) {
      mainTabNavigatorKey.currentState?.afterScannerClosed();
    });
  }

  static void goToHome() =>
      mainTabNavigatorKey.currentState?.goToBody(0, popActiveStack: true);

  static void goToWishlist() =>
      mainTabNavigatorKey.currentState?.goToBody(1, popActiveStack: true);

  static void goToPantry() =>
      mainTabNavigatorKey.currentState?.goToBody(2, popActiveStack: true);

  static void goToProfile() =>
      mainTabNavigatorKey.currentState?.goToBody(3, popActiveStack: true);

  /// Notifies Home / Pantry listeners (e.g. after wishlist → pantry).
  static void pingDataReload() {
    mainTabNavigatorKey.currentState?.notifyDataChanged();
  }

  /// Opens [RecipeSuggestionsScreen] on the Home tab (e.g. from expiry notifications).
  static void openRecipeSuggestions() {
    tryOpenRecipeSuggestions();
  }

  /// Returns whether the shell was ready and navigation ran.
  static bool tryOpenRecipeSuggestions() {
    final state = mainTabNavigatorKey.currentState;
    if (state == null) return false;
    state.openRecipeSuggestionsScreen();
    return true;
  }

  @Deprecated('Use goToPantry')
  static void openCart(BuildContext context) => goToPantry();

  static void openWishlist(BuildContext context) => goToWishlist();

  static void openProfile(BuildContext context) => goToProfile();

  static void openAddItems(BuildContext context) => goToPantry();

  @override
  State<MainTabNavigation> createState() => MainTabNavigationState();
}

class MainTabNavigationState extends State<MainTabNavigation> {
  int _bodyIndex = 0;

  final _reloadBus = _PantryReloadBus();

  late final List<GlobalKey<NavigatorState>> _navKeys =
      List<GlobalKey<NavigatorState>>.generate(4, (_) => GlobalKey());

  /// Bottom bar slot: 0 Home, 1 Wishlist, 2 Scan, 3 Pantry, 4 Profile
  int get _barIndex => switch (_bodyIndex) {
        0 => 0,
        1 => 1,
        2 => 3,
        3 => 4,
        _ => 0,
      };

  void notifyDataChanged() {
    if (mounted) _reloadBus.ping();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      NotificationService.instance.consumePendingLaunchNavigation();
    });
  }

  void afterScannerClosed() => notifyDataChanged();

  void openRecipeSuggestionsScreen() {
    goToBody(0, popActiveStack: true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final nav = _navKeys[0].currentState;
      if (nav == null) return;
      nav.push<void>(
        fadeSlideRoute<void>(const RecipeSuggestionsScreen()),
      );
    });
  }

  void goToBody(int index, {bool popActiveStack = true}) {
    if (!mounted) return;
    final next = index.clamp(0, 3);
    if (popActiveStack) {
      _navKeys[_bodyIndex].currentState?.popUntil((r) => r.isFirst);
    }
    setState(() => _bodyIndex = next);
  }

  void _onBarTap(int barIndex) {
    if (barIndex == 2) {
      final ctx = _navKeys[_bodyIndex].currentContext;
      if (ctx != null) {
        MainTabNavigation.openScanner(ctx);
      }
      return;
    }
    final body = switch (barIndex) {
      0 => 0,
      1 => 1,
      3 => 2,
      4 => 3,
      _ => 0,
    };
    goToBody(body, popActiveStack: true);
  }

  Widget _tabNavigator(int index) {
    return Navigator(
      key: _navKeys[index],
      initialRoute: '/',
      onGenerateRoute: (RouteSettings settings) {
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => _rootForTab(index),
        );
      },
    );
  }

  Widget _rootForTab(int index) {
    switch (index) {
      case 0:
        return HomeScreen(reloadListenable: _reloadBus);
      case 1:
        return MyWishlistScreen();
      case 2:
        return AddItemsScreen(reloadListenable: _reloadBus);
      case 3:
        return const ProfileScreen();
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  void dispose() {
    _reloadBus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        scaffoldBackgroundColor: MainTabNavigation.shellBackground,
      ),
      child: Scaffold(
        backgroundColor: MainTabNavigation.shellBackground,
        body: SafeArea(
          top: false,
          bottom: false,
          child: IndexedStack(
            index: _bodyIndex,
            children: [
              _tabNavigator(0),
              _tabNavigator(1),
              _tabNavigator(2),
              _tabNavigator(3),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Material(
            color: MainTabNavigation.navBarColor,
            child: BottomNavigationBar(
              type: BottomNavigationBarType.fixed,
              currentIndex: _barIndex,
              onTap: _onBarTap,
              backgroundColor: MainTabNavigation.navBarColor,
              selectedItemColor: MainTabNavigation.navSelected,
              unselectedItemColor: MainTabNavigation.navUnselected,
              selectedLabelStyle: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelStyle: const TextStyle(fontSize: 10),
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home_outlined),
                  activeIcon: Icon(Icons.home),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.favorite_border),
                  activeIcon: Icon(Icons.favorite),
                  label: 'Wishlist',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.qr_code_scanner),
                  label: 'Scan',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.inventory_2_outlined),
                  activeIcon: Icon(Icons.inventory_2),
                  label: 'Pantry',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person_outline),
                  activeIcon: Icon(Icons.person),
                  label: 'Profile',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
