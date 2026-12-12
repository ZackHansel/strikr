import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/strikr_theme.dart';
import '../../widgets/fitness_ui.dart';
import 'nutrition_plan_repository.dart';

class NutritionPlanPage extends StatefulWidget {
  const NutritionPlanPage({super.key, this.repository});

  final NutritionPlanRepository? repository;

  @override
  State<NutritionPlanPage> createState() => _NutritionPlanPageState();
}

class _NutritionPlanPageState extends State<NutritionPlanPage> {
  late final NutritionPlanRepository _repository;
  late final Stream<String> _goalStream;
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _mealsStream;
  late final Stream<DailyNutritionPlan?> _planStream;
  bool _generating = false;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? NutritionPlanRepository();
    _goalStream = _repository.watchGoal();
    _mealsStream = _repository.watchMeals();
    _planStream = _repository.watchTodayPlan();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: StrikrColors.background,
    appBar: AppBar(title: const Text('Nutrition Plan')),
    body: FitnessScreenBackground(
      child: SafeArea(
        top: false,
        child: StreamBuilder<String>(
          stream: _goalStream,
          initialData: 'maintain',
          builder: (context, goalSnapshot) {
            final goal = goalSnapshot.data ?? 'maintain';
            return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _mealsStream,
              builder: (context, mealsSnapshot) {
                if (mealsSnapshot.hasError) {
                  return _MessageState(
                    icon: Icons.cloud_off_outlined,
                    title: 'Could not load meals',
                    message:
                        'Check your connection and Firestore rules for the meals collection.',
                  );
                }
                if (mealsSnapshot.connectionState == ConnectionState.waiting &&
                    !mealsSnapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(color: StrikrColors.accent),
                  );
                }
                final meals = mealsSnapshot.data?.docs
                        .map(NutritionMeal.fromDocument)
                        .whereType<NutritionMeal>()
                        .toList() ??
                    const <NutritionMeal>[];
                return StreamBuilder<DailyNutritionPlan?>(
                  stream: _planStream,
                  builder: (context, planSnapshot) {
                    if (planSnapshot.hasError) {
                      return _MessageState(
                        icon: Icons.cloud_off_outlined,
                        title: 'Could not load today’s plan',
                        message: 'Check your Firestore connection and try again.',
                      );
                    }
                    return _buildContent(
                      goal: goal,
                      meals: meals,
                      plan: planSnapshot.data,
                      isLoadingMeals:
                          mealsSnapshot.connectionState == ConnectionState.waiting &&
                          !mealsSnapshot.hasData,
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    ),
  );

  Widget _buildContent({
    required String goal,
    required List<NutritionMeal> meals,
    required DailyNutritionPlan? plan,
    required bool isLoadingMeals,
  }) {
    final calorieRange = switch (goal) {
      'loss' => '300–500 kcal per meal',
      'gain' => '700–1,000 kcal per meal',
      _ => '500–700 kcal per meal',
    };
    final planMeals = {
      for (final meal in plan?.meals ?? const <NutritionMeal>[]) meal.category: meal,
    };
    final hasAnyMatches = NutritionPlanRepository.hasMatchingMeal(
      meals: meals,
      goal: goal,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        FitnessCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Your daily plan',
                style: TextStyle(
                  color: StrikrColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Goal: ${_goalLabel(goal)}',
                key: const Key('nutrition-plan-goal'),
                style: const TextStyle(
                  color: StrikrColors.accent,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Meal range: $calorieRange',
                style: const TextStyle(color: StrikrColors.textSecondary),
              ),
              if (plan != null && plan.goal != goal) ...[
                const SizedBox(height: 10),
                const Text(
                  'Your goal has changed. Generate a new plan to refresh these meals.',
                  style: TextStyle(color: StrikrColors.accent),
                ),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const Key('generate-nutrition-plan'),
                  onPressed: _generating || meals.isEmpty || !hasAnyMatches
                      ? null
                      : () => _generate(meals, goal),
                  icon: _generating
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.shuffle_rounded),
                  label: Text(_generating ? 'Generating…' : 'Generate new plan'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        if (meals.isEmpty)
          const _MessageState(
            icon: Icons.restaurant_menu_rounded,
            title: 'Your meal library is empty',
            message:
                'Add meal documents to the meals collection in Firebase Console. Each meal needs a name, calories, protein, carbs, fats, category, and imageUrl.',
          )
        else if (!hasAnyMatches)
          const _MessageState(
            icon: Icons.tune_rounded,
            title: 'No meals match this goal yet',
            message:
                'Add meals in the calorie range shown above for breakfast, lunch, or dinner, then generate your plan again.',
          )
        else ...[
          Row(
            children: [
              const Expanded(
                child: FitnessSectionHeader(title: 'Today’s meals'),
              ),
              if (plan != null)
                FitnessPill(
                  label: plan.dayKey,
                  icon: Icons.today_outlined,
                ),
            ],
          ),
          const SizedBox(height: 10),
          for (final category in nutritionPlanCategories) ...[
            _MealPlanCard(
              category: category,
              meal: planMeals[category],
              hasPlan: plan != null,
            ),
            const SizedBox(height: 12),
          ],
        ],
        if (isLoadingMeals) const LinearProgressIndicator(),
      ],
    );
  }

  String _goalLabel(String goal) => switch (goal) {
    'loss' => 'Lose Weight',
    'gain' => 'Gain Weight',
    _ => 'Maintain Weight',
  };

  Future<void> _generate(List<NutritionMeal> meals, String goal) async {
    setState(() => _generating = true);
    try {
      final chosen = NutritionPlanRepository.createPlan(
        meals: meals,
        goal: goal,
      );
      final plan = DailyNutritionPlan(
        dayKey: _todayKey(),
        goal: goal,
        meals: chosen.values.whereType<NutritionMeal>().toList(),
      );
      await _repository.saveTodayPlan(plan);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            plan.meals.isEmpty
                ? 'No matching meals were found.'
                : 'Your new daily plan is ready.',
          ),
        ),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not generate the plan: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _generating = false);
    }
  }

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }
}

class _MealPlanCard extends StatelessWidget {
  const _MealPlanCard({
    required this.category,
    required this.meal,
    required this.hasPlan,
  });

  final String category;
  final NutritionMeal? meal;
  final bool hasPlan;

  @override
  Widget build(BuildContext context) {
    final title = '${category[0].toUpperCase()}${category.substring(1)}';
    return FitnessCard(
      key: Key('nutrition-meal-$category'),
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: StrikrColors.accent,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          if (meal == null)
            Text(
              hasPlan
                  ? 'No meal matches this category and calorie range yet.'
                  : 'Generate a plan to choose a meal for today.',
              style: const TextStyle(color: StrikrColors.textSecondary),
            )
          else ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (meal!.imageUrl.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        meal!.imageUrl,
                        width: 72,
                        height: 72,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            _imagePlaceholder(),
                      ),
                    ),
                  ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        meal!.name,
                        style: const TextStyle(
                          color: StrikrColors.textPrimary,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_format(meal!.calories)} kcal',
                        style: const TextStyle(
                          color: StrikrColors.accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _MacroPill(label: 'Protein', value: meal!.protein),
                _MacroPill(label: 'Carbs', value: meal!.carbs),
                _MacroPill(label: 'Fats', value: meal!.fats),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _imagePlaceholder() => Container(
    width: 72,
    height: 72,
    color: StrikrColors.surfaceRaised,
    alignment: Alignment.center,
    child: const Icon(Icons.restaurant, color: StrikrColors.textSecondary),
  );

  String _format(double value) =>
      value == value.roundToDouble() ? value.toInt().toString() : value.toStringAsFixed(1);
}

class _MacroPill extends StatelessWidget {
  const _MacroPill({required this.label, required this.value});

  final String label;
  final double value;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: StrikrColors.surfaceRaised,
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: StrikrColors.border),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      child: Text(
        '$label ${value == value.roundToDouble() ? value.toInt() : value.toStringAsFixed(1)} g',
        style: const TextStyle(
          color: StrikrColors.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}

class _MessageState extends StatelessWidget {
  const _MessageState({required this.icon, required this.title, required this.message});

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => FitnessCard(
    padding: const EdgeInsets.all(18),
    child: Column(
      children: [
        Icon(icon, color: StrikrColors.accent, size: 30),
        const SizedBox(height: 10),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: StrikrColors.textPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: StrikrColors.textSecondary),
        ),
      ],
    ),
  );
}
