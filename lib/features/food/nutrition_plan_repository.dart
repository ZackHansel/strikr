import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

const nutritionCategories = ['breakfast', 'lunch', 'dinner', 'snack'];
const nutritionPlanCategories = ['breakfast', 'lunch', 'dinner'];
const nutritionGoals = ['maintain', 'loss', 'gain'];

class NutritionMeal {
  const NutritionMeal({
    required this.id,
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
    required this.category,
    this.imageUrl = '',
  });

  final String id;
  final String name;
  final double calories;
  final double protein;
  final double carbs;
  final double fats;
  final String category;
  final String imageUrl;

  static NutritionMeal? fromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    final name = data['name'];
    final category = data['category'];
    final calories = data['calories'];
    final protein = data['protein'];
    final carbs = data['carbs'];
    final fats = data['fats'];
    final imageUrl = data['imageUrl'];
    if (name is! String || name.trim().isEmpty ||
        category is! String || !nutritionCategories.contains(category) ||
        calories is! num || protein is! num || carbs is! num || fats is! num ||
        calories < 0 || protein < 0 || carbs < 0 || fats < 0 ||
        imageUrl is! String) {
      return null;
    }
    return NutritionMeal(
      id: document.id,
      name: name.trim(),
      calories: calories.toDouble(),
      protein: protein.toDouble(),
      carbs: carbs.toDouble(),
      fats: fats.toDouble(),
      category: category,
      imageUrl: imageUrl,
    );
  }

  Map<String, dynamic> toMap() => {
    'mealId': id,
    'name': name,
    'calories': calories,
    'protein': protein,
    'carbs': carbs,
    'fats': fats,
    'category': category,
    'imageUrl': imageUrl,
  };

  factory NutritionMeal.fromMap(Map<String, dynamic> data) => NutritionMeal(
    id: data['mealId'] as String? ?? '',
    name: data['name'] as String? ?? 'Meal',
    calories: (data['calories'] as num?)?.toDouble() ?? 0,
    protein: (data['protein'] as num?)?.toDouble() ?? 0,
    carbs: (data['carbs'] as num?)?.toDouble() ?? 0,
    fats: (data['fats'] as num?)?.toDouble() ?? 0,
    category: data['category'] as String? ?? '',
    imageUrl: data['imageUrl'] as String? ?? '',
  );
}

class DailyNutritionPlan {
  const DailyNutritionPlan({required this.dayKey, required this.goal, required this.meals});

  final String dayKey;
  final String goal;
  final List<NutritionMeal> meals;

  Map<String, dynamic> toMap() => {
    'dayKey': dayKey,
    'goal': goal,
    'meals': meals.map((meal) => meal.toMap()).toList(),
    'generatedAt': FieldValue.serverTimestamp(),
  };

  factory DailyNutritionPlan.fromMap(Map<String, dynamic> data) {
    final savedMeals = data['meals'];
    return DailyNutritionPlan(
      dayKey: data['dayKey'] as String? ?? '',
      goal: nutritionGoals.contains(data['goal'])
          ? data['goal'] as String
          : 'maintain',
      meals: savedMeals is List
          ? savedMeals
                .whereType<Map>()
                .map((meal) => NutritionMeal.fromMap(
                      Map<String, dynamic>.from(meal),
                    ))
                .toList()
          : const [],
    );
  }
}

class NutritionPlanRepository {
  NutritionPlanRepository({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  String? get _userId => _auth.currentUser?.uid;

  Stream<QuerySnapshot<Map<String, dynamic>>> watchMeals() =>
      _db.collection('meals').snapshots();

  Stream<String> watchGoal() {
    final userId = _userId;
    if (userId == null) return Stream.value('maintain');
    return _settings(userId).snapshots().map((snapshot) {
      final goal = snapshot.data()?['goal'];
      return nutritionGoals.contains(goal) ? goal as String : 'maintain';
    });
  }

  Stream<DailyNutritionPlan?> watchTodayPlan() {
    final userId = _userId;
    if (userId == null) return Stream.value(null);
    return _dailyPlan(userId, _todayKey()).snapshots().map((snapshot) {
      final data = snapshot.data();
      return data == null ? null : DailyNutritionPlan.fromMap(data);
    });
  }

  Future<void> saveTodayPlan(DailyNutritionPlan plan) async {
    final userId = _userId;
    if (userId == null) throw StateError('Sign in to generate a meal plan.');
    await _dailyPlan(userId, plan.dayKey).set(plan.toMap());
  }

  static Map<String, NutritionMeal?> createPlan({
    required List<NutritionMeal> meals,
    required String goal,
    Random? random,
  }) {
    final calorieRange = switch (goal) {
      'loss' => (300.0, 500.0),
      'gain' => (700.0, 1000.0),
      _ => (500.0, 700.0),
    };
    final chooser = random ?? Random();
    return {
      for (final category in nutritionPlanCategories)
        category: _pickMeal(
          meals,
          category,
          calorieRange.$1,
          calorieRange.$2,
          chooser,
        ),
    };
  }

  static bool hasMatchingMeal({
    required List<NutritionMeal> meals,
    required String goal,
  }) {
    final calorieRange = switch (goal) {
      'loss' => (300.0, 500.0),
      'gain' => (700.0, 1000.0),
      _ => (500.0, 700.0),
    };
    return meals.any(
      (meal) => nutritionPlanCategories.contains(meal.category) &&
          meal.calories >= calorieRange.$1 &&
          meal.calories <= calorieRange.$2,
    );
  }

  static NutritionMeal? _pickMeal(
    List<NutritionMeal> meals,
    String category,
    double minCalories,
    double maxCalories,
    Random random,
  ) {
    final candidates = meals
        .where(
          (meal) => meal.category == category &&
              meal.calories >= minCalories &&
              meal.calories <= maxCalories,
        )
        .toList();
    if (candidates.isEmpty) return null;
    return candidates[random.nextInt(candidates.length)];
  }

  DocumentReference<Map<String, dynamic>> _settings(String userId) =>
      _db.collection('users').doc(userId).collection('private').doc('settings');

  DocumentReference<Map<String, dynamic>> _dailyPlan(
    String userId,
    String dayKey,
  ) => _db
      .collection('users')
      .doc(userId)
      .collection('private')
      .doc('nutritionPlans')
      .collection('days')
      .doc(dayKey);

  static String _todayKey([DateTime? date]) {
    final value = date ?? DateTime.now();
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '${value.year}-$month-$day';
  }
}
