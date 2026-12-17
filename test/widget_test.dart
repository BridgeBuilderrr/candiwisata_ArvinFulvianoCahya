// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:joy/providers/auth_provider.dart';
import 'package:joy/providers/favorite_provider.dart';
import 'package:joy/main.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('main navigation and search work', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final authProvider = AuthProvider()..signIn('tester');
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => FavoriteProvider()),
          ChangeNotifierProvider.value(value: authProvider),
        ],
        child: const MyApp(),
      ),
    );

    expect(find.text('Wisata Candi'), findsOneWidget);
    expect(find.text('Candi Borobudur'), findsOneWidget);

    await tester.tap(find.text('Search').last);
    await tester.pumpAndSettle();
    expect(find.text('Search Candi'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Mendut');
    await tester.pumpAndSettle();
    expect(find.text('Candi Mendut'), findsOneWidget);
    expect(find.text('Candi Borobudur'), findsNothing);

    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.camera_alt));
    await tester.pumpAndSettle();
    expect(find.text('Image Source'), findsOneWidget);
    expect(find.text('Gallery'), findsOneWidget);
    expect(find.text('Camera'), findsOneWidget);
  });
}
