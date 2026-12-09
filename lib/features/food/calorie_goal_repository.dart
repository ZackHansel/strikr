import 'package:shared_preferences/shared_preferences.dart';

/// Local storage boundary for the signed-in user's daily calorie target.
/// Replace or decorate this repository when Firestore sync is introduced.
class CalorieGoalRepository {
  const CalorieGoalRepository();

  static const String storageKey = 'food_log.daily_calorie_goal';
  static const int defaultGoal = 2000;

  Future<int> loadGoal() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getInt(storageKey) ?? defaultGoal;
  }

  Future<void> saveGoal(int goal) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt(storageKey, goal);
  }
}
