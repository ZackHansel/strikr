import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:strikr/features/auth/signup_page.dart';
import 'package:strikr/features/boxing/boxing_trainer_page.dart';
import 'package:strikr/features/categories/category_page.dart';
import 'package:strikr/features/food/food_log_page.dart';
import 'package:strikr/features/home/home_dashboard_page.dart';
import 'package:strikr/features/workouts/gym_log_page.dart';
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

  testWidgets(
    'category tools keep the requested chips without Diet Calculator',
    (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: CategoryPage()));

      expect(find.text('Schedule'), findsOneWidget);
      expect(find.text('BMI Calculator'), findsOneWidget);
      expect(find.text('Nutrition Plan'), findsNothing);
      expect(find.text('Diet Calculator'), findsNothing);
    },
  );

  testWidgets('Boxing Trainer keeps the video responsive while the page scrolls', (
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
    final leftPunchX = tester.getCenter(find.text('Jab')).dx;
    final centerVideoX = tester.getCenter(videoStage).dx;
    final rightPunchX = tester.getCenter(find.text('Cross')).dx;
    expect(leftPunchX, lessThan(centerVideoX));
    expect(centerVideoX, lessThan(rightPunchX));

    await tester.drag(
      find.byKey(const Key('boxing-page-scroll')),
      const Offset(0, -700),
    );
    await tester.pumpAndSettle();

    expect(videoStage, findsOneWidget);
    expect(tester.getTopLeft(videoStage).dy, lessThan(400));

    await tester.binding.setSurfaceSize(const Size(320, 568));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('boxing-page-scroll')), findsOneWidget);
    expect(tester.getSize(videoStage).width, lessThanOrEqualTo(288));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'active boxing training hides punch buttons and pause restores them',
    (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() async => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const MaterialApp(home: BoxingTrainerPage()));
      await tester.pumpAndSettle();
      final videoStage = find.byKey(const Key('boxing-video-stage'));
      final idleVideoSize = tester.getSize(videoStage);
      await tester.tap(find.text('Start training'));
      await tester.pump();

      expect(find.text('IN SESSION'), findsOneWidget);
      expect(find.text('03:00'), findsOneWidget);
      expect(find.byKey(const Key('boxing-active-page-scroll')), findsOneWidget);
      final activeCombo = find.byKey(const Key('boxing-active-combo'));
      expect(videoStage, findsOneWidget);
      expect(
        tester.getSize(videoStage).width,
        closeTo(idleVideoSize.width, 1),
      );
      expect(
        tester.getSize(videoStage).height,
        closeTo(idleVideoSize.height, 1),
      );
      expect(activeCombo, findsOneWidget);
      expect(find.byKey(const Key('boxing-active-combo-list')), findsNothing);
      expect(
        find.byKey(const Key('boxing-active-combo-name')),
        findsOneWidget,
      );
      expect(find.text('NOW PLAYING'), findsOneWidget);
      expect(
        tester.getTopLeft(videoStage).dy,
        lessThan(tester.getTopLeft(find.text('03:00')).dy),
      );
      expect(find.text('Jab'), findsNothing);
      expect(find.text('Left Hook'), findsNothing);
      expect(find.text('Left Upper'), findsNothing);
      expect(find.text('Left Body'), findsNothing);
      expect(find.text('Cross'), findsNothing);
      expect(find.text('Right Hook'), findsNothing);
      expect(find.text('Right Upper'), findsNothing);
      expect(find.text('Right Body'), findsNothing);
      expect(tester.takeException(), isNull);

      await tester.binding.setSurfaceSize(const Size(320, 568));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('boxing-active-page-scroll')), findsOneWidget);
      expect(tester.getSize(videoStage).width, lessThanOrEqualTo(288));
      expect(
        tester.getBottomRight(find.byKey(const Key('boxing-end-training'))).dy,
        lessThanOrEqualTo(568),
      );
      expect(tester.takeException(), isNull);

      await tester.tap(find.byKey(const Key('boxing-pause-training')));
      await tester.pump();

      expect(find.text('PAUSED'), findsOneWidget);
      expect(find.text('Jab'), findsOneWidget);
      expect(find.text('Cross'), findsOneWidget);
      expect(find.text('Left Hook'), findsOneWidget);
      expect(find.text('Left Upper'), findsOneWidget);
      expect(find.text('Left Body'), findsOneWidget);
      expect(find.text('Right Hook'), findsOneWidget);
      expect(find.text('Right Upper'), findsOneWidget);
      expect(find.text('Right Body'), findsOneWidget);
    },
  );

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

  testWidgets('signup rejects empty fields without contacting Firebase', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: SignUpPage()));
    await tester.ensureVisible(find.text('Sign Up'));
    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();

    expect(find.text('Please fill in all fields.'), findsOneWidget);
  });

  testWidgets('Home shows new training cards and keeps weekly progress and Explore', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() async => tester.binding.setSurfaceSize(null));
    final weeklyCount = ValueNotifier<int>(1);
    var openedBoxingClasses = false;
    var openedNutritionPlan = false;
    var openedStrengthTraining = false;

    await tester.pumpWidget(
      MaterialApp(
        home: HomeDashboardPage(
          weeklyActivityCount: weeklyCount,
          onOpenBoxingClasses: () => openedBoxingClasses = true,
          onOpenNutritionPlan: () => openedNutritionPlan = true,
          onOpenStrengthTraining: () => openedStrengthTraining = true,
          onOpenProfile: () {},
          onOpenChat: () {},
          onOpenLiveClasses: () {},
          onOpenTools: () {},
        ),
      ),
    );

    expect(find.text('Your training'), findsNothing);
    expect(find.text('1 / 5 sessions'), findsOneWidget);
    expect(find.text('Explore Zenixx'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Boxing Classes'), 250);
    expect(find.text('Nutrition Plan'), findsOneWidget);
    expect(find.text('Strength Training'), findsOneWidget);
    expect(find.text('Boxing Trainer'), findsNothing);
    expect(find.text('Food Log'), findsNothing);
    expect(find.text('Gym Log'), findsNothing);

    await tester.ensureVisible(find.text('Boxing Classes'));
    await tester.tap(find.text('Boxing Classes'));
    expect(openedBoxingClasses, isTrue);
    await tester.ensureVisible(find.text('Nutrition Plan'));
    await tester.tap(find.text('Nutrition Plan'));
    expect(openedNutritionPlan, isTrue);
    await tester.ensureVisible(find.text('Strength Training'));
    await tester.tap(find.text('Strength Training'));
    expect(openedStrengthTraining, isTrue);
    expect(find.text('Chat'), findsOneWidget);
    expect(find.text('Live Classes'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    weeklyCount.dispose();
  });

  testWidgets('Food Log adds a meal and updates calorie totals', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() async => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MaterialApp(home: FoodLogPage()));
    await tester.pumpAndSettle();
    expect(find.text('Food Log'), findsOneWidget);
    expect(find.text('0 / 2000'), findsOneWidget);
    expect(find.byKey(const Key('open-nutrition-plan')), findsOneWidget);

    await tester.tap(find.text('Add meal'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Oatmeal');
    await tester.enterText(find.byType(TextFormField).at(1), '300');
    await tester.ensureVisible(find.text('Save meal'));
    await tester.tap(find.text('Save meal'));
    await tester.pumpAndSettle();

    expect(find.text('Oatmeal'), findsOneWidget);
    expect(find.text('300 kcal'), findsOneWidget);
    expect(find.text('300 / 2000'), findsOneWidget);
  });

  testWidgets('Food Log updates calorie and macro goals from a preset', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() async => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MaterialApp(home: FoodLogPage()));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('calorie-goal-selector')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2500 kcal').last);
    await tester.pumpAndSettle();

    expect(find.text('0 / 2500'), findsOneWidget);
    expect(find.text(' / 188 g'), findsOneWidget);
    expect(find.text(' / 281 g'), findsOneWidget);
    expect(find.text(' / 69 g'), findsOneWidget);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getInt('food_log.daily_calorie_goal'), 2500);
  });

  testWidgets('Food Log saves a custom calorie goal', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() async => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MaterialApp(home: FoodLogPage()));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('calorie-goal-selector')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Custom goal').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('custom-calorie-goal')), '1750');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('0 / 1750'), findsOneWidget);
    expect(find.text('1750 kcal left'), findsOneWidget);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getInt('food_log.daily_calorie_goal'), 1750);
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
