import 'package:flutter_test/flutter_test.dart';
import 'package:strikr/features/food/nutrition_plan_repository.dart';

void main() {
  const meals = [
    NutritionMeal(
      id: 'breakfast-loss',
      name: 'Light breakfast',
      calories: 420,
      protein: 24,
      carbs: 45,
      fats: 12,
      category: 'breakfast',
    ),
    NutritionMeal(
      id: 'breakfast-maintain',
      name: 'Balanced breakfast',
      calories: 620,
      protein: 30,
      carbs: 70,
      fats: 18,
      category: 'breakfast',
    ),
    NutritionMeal(
      id: 'breakfast-gain',
      name: 'Large breakfast',
      calories: 820,
      protein: 42,
      carbs: 92,
      fats: 26,
      category: 'breakfast',
    ),
    NutritionMeal(
      id: 'lunch-loss',
      name: 'Light lunch',
      calories: 500,
      protein: 35,
      carbs: 50,
      fats: 14,
      category: 'lunch',
    ),
    NutritionMeal(
      id: 'dinner-maintain',
      name: 'Balanced dinner',
      calories: 700,
      protein: 40,
      carbs: 75,
      fats: 20,
      category: 'dinner',
    ),
    NutritionMeal(
      id: 'snack-gain',
      name: 'High-calorie snack',
      calories: 900,
      protein: 20,
      carbs: 80,
      fats: 35,
      category: 'snack',
    ),
  ];

  test('loss plan filters meals to 300–500 kcal and daily meal categories', () {
    final plan = NutritionPlanRepository.createPlan(
      meals: meals,
      goal: 'loss',
    );

    expect(plan['breakfast']?.id, 'breakfast-loss');
    expect(plan['lunch']?.id, 'lunch-loss');
    expect(plan['dinner'], isNull);
    expect(plan.keys, containsAll(['breakfast', 'lunch', 'dinner']));
    expect(plan.values, isNot(contains(meals.last)));
  });

  test('maintain and gain goals use their calorie ranges', () {
    final maintain = NutritionPlanRepository.createPlan(
      meals: meals,
      goal: 'maintain',
    );
    final gain = NutritionPlanRepository.createPlan(
      meals: meals,
      goal: 'gain',
    );

    expect(maintain['breakfast']?.id, 'breakfast-maintain');
    expect(maintain['dinner']?.id, 'dinner-maintain');
    expect(gain['breakfast']?.id, 'breakfast-gain');
    expect(gain['breakfast']!.calories, inInclusiveRange(700, 1000));
    expect(gain['lunch'], isNull);
    expect(gain['dinner'], isNull);
  });

  test('eligibility check is deterministic and ignores snacks and wrong ranges', () {
    expect(
      NutritionPlanRepository.hasMatchingMeal(meals: meals, goal: 'loss'),
      isTrue,
    );
    expect(
      NutritionPlanRepository.hasMatchingMeal(
        meals: [meals.last],
        goal: 'gain',
      ),
      isFalse,
    );
    expect(
      NutritionPlanRepository.hasMatchingMeal(
        meals: [meals.first],
        goal: 'gain',
      ),
      isFalse,
    );
  });
}
