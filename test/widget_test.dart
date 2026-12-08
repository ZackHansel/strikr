import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:strikr/features/auth/signup_page.dart';
import 'package:strikr/navigation/app_routes.dart';
import 'package:strikr/features/workouts/workouts_page.dart';

void main() {
  testWidgets('shows the available boxing workouts', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: WorkoutsPage()));

    expect(find.text('Beginner Shadow Boxing'), findsOneWidget);
    expect(find.text('Heavy Bag Session'), findsOneWidget);
    expect(find.text('Speed & Footwork'), findsOneWidget);
    expect(find.text('Full Body Cardio'), findsOneWidget);
  });

  testWidgets('signup navigates to the registered main route', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: const SignUpPage(),
        routes: {
          AppRoutes.main: (_) =>
              const Scaffold(body: Text('Main route reached')),
        },
      ),
    );

    await tester.enterText(find.byType(TextField).at(0), 'Win');
    await tester.enterText(find.byType(TextField).at(1), 'win@example.com');
    await tester.enterText(find.byType(TextField).at(2), 'pass123');
    await tester.enterText(find.byType(TextField).at(3), 'pass123');
    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();

    expect(find.text('Main route reached'), findsOneWidget);
  });
}
