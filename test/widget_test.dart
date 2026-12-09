import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:strikr/features/boxing/boxing_trainer_page.dart';
import 'package:strikr/features/auth/signup_page.dart';
import 'package:strikr/features/food/food_log_page.dart';
import 'package:strikr/features/home/home_dashboard_page.dart';
import 'package:strikr/features/workouts/gym_log_page.dart';
import 'package:strikr/features/workouts/workouts_page.dart';
import 'package:strikr/navigation/app_routes.dart';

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

  testWidgets('Boxing Trainer keeps the video visible while controls scroll', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() async => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MaterialApp(home: BoxingTrainerPage()));
    await tester.pumpAndSettle();

    expect(find.text('Boxing Trainer'), findsNothing);
    expect(find.text('Jab'), findsOneWidget);
    expect(find.text('Left Hook'), findsOneWidget);
    expect(find.text('Left Upper'), findsOneWidget);
    expect(find.text('Left Body'), findsOneWidget);
    expect(find.text('Cross'), findsOneWidget);
    expect(find.text('Right Hook'), findsOneWidget);
    expect(find.text('Right Upper'), findsOneWidget);
    expect(find.text('Right Body'), findsOneWidget);
    final videoStage = find.byKey(const Key('boxing-video-stage'));
    expect(videoStage, findsOneWidget);
    expect(tester.getTopLeft(videoStage).dy, lessThan(100));

    await tester.drag(
      find.byKey(const Key('boxing-controls-scroll')),
      const Offset(0, -700),
    );
    await tester.pumpAndSettle();

    expect(videoStage, findsOneWidget);
    expect(tester.getTopLeft(videoStage).dy, lessThan(400));
  });

  testWidgets('Boxing Trainer uses left-video-right layout on wide screens', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    addTearDown(() async => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MaterialApp(home: BoxingTrainerPage()));
    await tester.pumpAndSettle();

    final leftPunch = tester.getCenter(find.text('Jab')).dx;
    final videoCenter = tester
        .getCenter(find.byKey(const Key('boxing-video-stage')))
        .dx;
    final rightPunch = tester.getCenter(find.text('Cross')).dx;
    expect(leftPunch, lessThan(videoCenter));
    expect(videoCenter, lessThan(rightPunch));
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

  testWidgets('Home shows feature links and live weekly activity', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() async => tester.binding.setSurfaceSize(null));
    final weeklyCount = ValueNotifier<int>(1);
    var openedBoxing = false;

    await tester.pumpWidget(
      MaterialApp(
        home: HomeDashboardPage(
          weeklyActivityCount: weeklyCount,
          onOpenBoxing: () => openedBoxing = true,
          onOpenFood: () {},
          onOpenGym: () {},
          onOpenProfile: () {},
          onOpenChat: () {},
          onOpenLiveClasses: () {},
          onOpenTools: () {},
        ),
      ),
    );

    expect(find.text('Boxing Trainer'), findsOneWidget);
    expect(find.text('Food Log'), findsOneWidget);
    expect(find.text('1 / 5 sessions'), findsOneWidget);
    await tester.tap(find.text('Boxing Trainer'));
    expect(openedBoxing, isTrue);
    await tester.scrollUntilVisible(find.text('Gym Log'), 250);
    expect(find.text('Gym Log'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    weeklyCount.dispose();
  });

  testWidgets('Food Log adds a meal and updates calorie totals', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() async => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MaterialApp(home: FoodLogPage()));
    expect(find.text('Food Log'), findsOneWidget);
    expect(find.text('0 / 2200'), findsOneWidget);

    await tester.tap(find.text('Add meal'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Oatmeal');
    await tester.enterText(find.byType(TextFormField).at(1), '300');
    await tester.ensureVisible(find.text('Save meal'));
    await tester.tap(find.text('Save meal'));
    await tester.pumpAndSettle();

    expect(find.text('Oatmeal'), findsOneWidget);
    expect(find.text('300 kcal'), findsOneWidget);
    expect(find.text('300 / 2200'), findsOneWidget);
  });

  testWidgets('Gym Log records activity and launches a workout', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() async => tester.binding.setSurfaceSize(null));
    final activityCounts = <int>[];
    var startedWorkout = false;

    await tester.pumpWidget(
      MaterialApp(
        home: GymLogPage(
          onStartWorkout: () => startedWorkout = true,
          onActivityCountChanged: activityCounts.add,
        ),
      ),
    );

    expect(find.text('/ 5 sessions'), findsOneWidget);
    await tester.tap(find.byTooltip('Add activity').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Push-ups');
    await tester.tap(find.text('Save activity'));
    await tester.pumpAndSettle();

    expect(find.text('Push-ups'), findsOneWidget);
    expect(find.text('3 sets  ·  10 reps'), findsOneWidget);
    expect(activityCounts.last, 1);
    await tester.tap(find.text('Start Workout'));
    expect(startedWorkout, isTrue);
  });
}
