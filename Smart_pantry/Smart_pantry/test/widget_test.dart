import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_pantry/main.dart';
import 'package:smart_pantry/screens/start_screen.dart';

void main() {
  testWidgets('App bootstraps to start screen when logged out', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const SmartPantryApp());
    await tester.pumpAndSettle();
    expect(find.byType(StartScreen), findsOneWidget);
  });
}
