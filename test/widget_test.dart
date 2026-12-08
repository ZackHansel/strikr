import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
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
}
