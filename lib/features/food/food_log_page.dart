import 'package:material_ui/material_ui.dart';

import '../../theme/strikr_theme.dart';
import '../../widgets/fitness_ui.dart';
import 'calorie_goal_repository.dart';
import 'nutrition_plan_page.dart';

class FoodLogPage extends StatefulWidget {
  const FoodLogPage({super.key});

  @override
  State<FoodLogPage> createState() => _FoodLogPageState();
}

class _FoodLogPageState extends State<FoodLogPage> {
  static const List<int> _calorieGoalPresets = [1500, 1800, 2000, 2200, 2500];
  static const int _customGoalOption = -1;
  static const List<String> _mealTypes = ['Breakfast', 'Lunch', 'Dinner'];

  final CalorieGoalRepository _goalRepository = const CalorieGoalRepository();
  final List<_FoodEntry> _entries = [];
  int _calorieGoal = CalorieGoalRepository.defaultGoal;
  bool _isCustomGoal = false;
  bool _isSavingGoal = false;
  final TextEditingController _customGoalController = TextEditingController();

  int get _calories => _entries.fold(0, (sum, entry) => sum + entry.calories);
  int get _protein => _entries.fold(0, (sum, entry) => sum + entry.protein);
  int get _carbs => _entries.fold(0, (sum, entry) => sum + entry.carbs);
  int get _fat => _entries.fold(0, (sum, entry) => sum + entry.fat);
  int get _proteinGoal => (_calorieGoal * 0.30 / 4).round();
  int get _carbsGoal => (_calorieGoal * 0.45 / 4).round();
  int get _fatGoal => (_calorieGoal * 0.25 / 9).round();

  @override
  void initState() {
    super.initState();
    _loadCalorieGoal();
  }

  @override
  void dispose() {
    _customGoalController.dispose();
    super.dispose();
  }

  Future<void> _loadCalorieGoal() async {
    final goal = await _goalRepository.loadGoal();
    if (!mounted) return;
    setState(() {
      _calorieGoal = goal;
      _isCustomGoal = !_calorieGoalPresets.contains(goal);
      _customGoalController.text = goal.toString();
    });
  }

  Future<void> _selectCalorieGoal(int? value) async {
    if (value == null) return;
    if (value == _customGoalOption) {
      setState(() {
        _isCustomGoal = true;
        _customGoalController.text = _calorieGoal.toString();
      });
      return;
    }
    await _saveCalorieGoal(value, isCustom: false);
  }

  Future<void> _saveCustomCalorieGoal() async {
    final goal = int.tryParse(_customGoalController.text.trim());
    if (goal == null || goal < 500 || goal > 10000) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a goal from 500 to 10000 kcal.')),
      );
      return;
    }
    await _saveCalorieGoal(goal, isCustom: true);
  }

  Future<void> _saveCalorieGoal(int goal, {required bool isCustom}) async {
    setState(() => _isSavingGoal = true);
    try {
      await _goalRepository.saveGoal(goal);
      if (!mounted) return;
      setState(() {
        _calorieGoal = goal;
        _isCustomGoal = isCustom;
      });
    } finally {
      if (mounted) setState(() => _isSavingGoal = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: StrikrColors.background,
      body: FitnessScreenBackground(
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 120),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _buildHeader(),
                    const SizedBox(height: 22),
                    _buildCalorieGoalSelector(),
                    const SizedBox(height: 14),
                    _buildCaloriesCard(),
                    const SizedBox(height: 14),
                    _buildMacrosCard(),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      key: const Key('open-nutrition-plan'),
                      onPressed: () => Navigator.of(context).push<void>(
                        MaterialPageRoute<void>(
                          builder: (_) => const NutritionPlanPage(),
                        ),
                      ),
                      icon: const Icon(Icons.auto_awesome_outlined),
                      label: const Text('Open Nutrition Plan'),
                    ),
                    const SizedBox(height: 26),
                    Row(
                      children: [
                        const Expanded(
                          child: FitnessSectionHeader(title: 'Today’s meals'),
                        ),
                        FitnessPill(
                          label: '${_entries.length} items',
                          icon: Icons.restaurant_outlined,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    for (final type in _mealTypes) ...[
                      _buildMealSection(type),
                      const SizedBox(height: 12),
                    ],
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 10, 20, 16),
        child: FilledButton.icon(
          onPressed: () => _showAddMealSheet(),
          icon: const Icon(Icons.add_rounded, size: 22),
          label: const Text('Add meal'),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(58),
            elevation: 8,
            shadowColor: StrikrColors.accent.withValues(alpha: 0.25),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final now = DateTime.now();
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${weekdays[now.weekday - 1].toUpperCase()}  •  ${months[now.month - 1].toUpperCase()} ${now.day}',
                style: const TextStyle(
                  color: StrikrColors.accent,
                  fontSize: 11,
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Food Log',
                style: TextStyle(
                  color: StrikrColors.textPrimary,
                  fontSize: 30,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        Container(
          height: 46,
          width: 46,
          decoration: BoxDecoration(
            color: StrikrColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: StrikrColors.border),
          ),
          child: const Icon(
            Icons.calendar_today_rounded,
            size: 19,
            color: StrikrColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildCalorieGoalSelector() {
    return FitnessCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Daily calorie goal',
            style: TextStyle(
              color: StrikrColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          InputDecorator(
            decoration: const InputDecoration(
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              border: OutlineInputBorder(),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                key: const Key('calorie-goal-selector'),
                value: _isCustomGoal ? _customGoalOption : _calorieGoal,
                isExpanded: true,
                items: [
                  for (final goal in _calorieGoalPresets)
                    DropdownMenuItem(value: goal, child: Text('$goal kcal')),
                  const DropdownMenuItem(
                    value: _customGoalOption,
                    child: Text('Custom goal'),
                  ),
                ],
                onChanged: _isSavingGoal ? null : _selectCalorieGoal,
              ),
            ),
          ),
          if (_isCustomGoal) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('custom-calorie-goal'),
                    controller: _customGoalController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Custom goal',
                      suffixText: 'kcal',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton(
                  onPressed: _isSavingGoal ? null : _saveCustomCalorieGoal,
                  child: _isSavingGoal
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCaloriesCard() {
    final remaining = (_calorieGoal - _calories).clamp(0, _calorieGoal);
    final progress = (_calories / _calorieGoal).clamp(0.0, 1.0).toDouble();
    return FitnessCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Daily calories',
                  style: TextStyle(
                    color: StrikrColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(
                Icons.bolt_rounded,
                size: 17,
                color: StrikrColors.accent.withValues(alpha: 0.9),
              ),
              const SizedBox(width: 4),
              const Text(
                'ENERGY',
                style: TextStyle(
                  color: StrikrColors.textSecondary,
                  fontSize: 10,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              SizedBox(
                width: 118,
                height: 118,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 10,
                        strokeCap: StrokeCap.round,
                        backgroundColor: StrikrColors.border,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          StrikrColors.accent,
                        ),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$_calories',
                          style: const TextStyle(
                            color: StrikrColors.textPrimary,
                            fontSize: 27,
                            fontWeight: FontWeight.w800,
                            height: 1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'KCAL',
                          style: TextStyle(
                            color: StrikrColors.textSecondary,
                            fontSize: 10,
                            letterSpacing: 1.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'CONSUMED / GOAL',
                      style: TextStyle(
                        color: StrikrColors.textSecondary,
                        fontSize: 10,
                        letterSpacing: 1.1,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$_calories / $_calorieGoal',
                      style: const TextStyle(
                        color: StrikrColors.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      '$remaining kcal left',
                      style: const TextStyle(
                        color: StrikrColors.accent,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Daily target',
                      style: TextStyle(
                        color: StrikrColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMacrosCard() {
    return FitnessCard(
      padding: const EdgeInsets.fromLTRB(18, 17, 18, 16),
      child: Column(
        children: [
          _MacroRow(
            label: 'Protein',
            amount: _protein,
            goal: _proteinGoal,
            unit: 'g',
            start: StrikrColors.accent,
            end: StrikrColors.accentSecondary,
          ),
          const SizedBox(height: 16),
          _MacroRow(
            label: 'Carbs',
            amount: _carbs,
            goal: _carbsGoal,
            unit: 'g',
            start: const Color(0xFF59D9C2),
            end: const Color(0xFF55A9D8),
          ),
          const SizedBox(height: 16),
          _MacroRow(
            label: 'Fat',
            amount: _fat,
            goal: _fatGoal,
            unit: 'g',
            start: const Color(0xFFFFC35C),
            end: const Color(0xFFFF8A65),
          ),
        ],
      ),
    );
  }

  Widget _buildMealSection(String type) {
    final entries = _entries.where((entry) => entry.type == type).toList();
    final icon = switch (type) {
      'Breakfast' => Icons.wb_twilight_rounded,
      'Lunch' => Icons.wb_sunny_rounded,
      _ => Icons.nights_stay_rounded,
    };
    return FitnessCard(
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 13),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 35,
                height: 35,
                decoration: BoxDecoration(
                  color: StrikrColors.accent.withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: StrikrColors.accent, size: 18),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  type,
                  style: const TextStyle(
                    color: StrikrColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () => _showAddMealSheet(initialType: type),
                icon: const Icon(Icons.add_rounded, size: 17),
                label: const Text('Add'),
                style: TextButton.styleFrom(
                  foregroundColor: StrikrColors.accent,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
              ),
            ],
          ),
          if (entries.isEmpty) ...[
            const Divider(height: 13, color: StrikrColors.border),
            const Padding(
              padding: EdgeInsets.only(top: 5, bottom: 7),
              child: Row(
                children: [
                  Icon(
                    Icons.circle_outlined,
                    color: StrikrColors.textSecondary,
                    size: 15,
                  ),
                  SizedBox(width: 9),
                  Text(
                    'Nothing logged yet',
                    style: TextStyle(
                      color: StrikrColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            const Divider(height: 13, color: StrikrColors.border),
            for (final entry in entries) _buildEntry(entry),
          ],
        ],
      ),
    );
  }

  Widget _buildEntry(_FoodEntry entry) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.name,
                  style: const TextStyle(
                    color: StrikrColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'P ${entry.protein}g  ·  C ${entry.carbs}g  ·  F ${entry.fat}g',
                  style: const TextStyle(
                    color: StrikrColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${entry.calories} kcal',
            style: const TextStyle(
              color: StrikrColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            tooltip: 'Delete ${entry.name}',
            onPressed: () => setState(() => _entries.remove(entry)),
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: StrikrColors.textSecondary,
              size: 19,
            ),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }

  Future<void> _showAddMealSheet({String? initialType}) async {
    final result = await showModalBottomSheet<_FoodEntry>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddMealSheet(initialType: initialType),
    );
    if (result != null && mounted) {
      setState(() => _entries.add(result));
    }
  }
}

class _MacroRow extends StatelessWidget {
  const _MacroRow({
    required this.label,
    required this.amount,
    required this.goal,
    required this.unit,
    required this.start,
    required this.end,
  });
  final String label;
  final int amount;
  final int goal;
  final String unit;
  final Color start;
  final Color end;

  @override
  Widget build(BuildContext context) {
    final progress = (amount / goal).clamp(0.0, 1.0).toDouble();
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: StrikrColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              '$amount',
              style: const TextStyle(
                color: StrikrColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              ' / $goal $unit',
              style: const TextStyle(
                color: StrikrColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        FitnessProgressBar(
          value: progress,
          height: 7,
          startColor: start,
          endColor: end,
        ),
      ],
    );
  }
}

class _FoodEntry {
  const _FoodEntry({
    required this.name,
    required this.type,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
  });
  final String name;
  final String type;
  final int calories;
  final int protein;
  final int carbs;
  final int fat;
}

class _AddMealSheet extends StatefulWidget {
  final String? initialType;

  const _AddMealSheet({this.initialType});

  @override
  State<_AddMealSheet> createState() => _AddMealSheetState();
}

class _AddMealSheetState extends State<_AddMealSheet> {
  static const _mealTypes = ['Breakfast', 'Lunch', 'Dinner'];

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _caloriesController = TextEditingController();
  final _proteinController = TextEditingController(text: '0');
  final _carbsController = TextEditingController(text: '0');
  final _fatController = TextEditingController(text: '0');
  late String _selectedType;

  @override
  void initState() {
    super.initState();
    _selectedType = _mealTypes.contains(widget.initialType)
        ? widget.initialType!
        : _mealTypes.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    super.dispose();
  }

  String? _numberValidator(String? value) {
    final parsed = int.tryParse(value?.trim() ?? '');
    if (parsed == null || parsed < 0) return 'Use 0 or more';
    return null;
  }

  Widget _numberField(TextEditingController controller, String label) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        suffixText: 'g',
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 11,
          vertical: 17,
        ),
      ),
      validator: _numberValidator,
    );
  }

  void _save() {
    if (_formKey.currentState?.validate() != true) return;
    Navigator.of(context).pop(
      _FoodEntry(
        name: _nameController.text.trim(),
        type: _selectedType,
        calories: int.parse(_caloriesController.text.trim()),
        protein: int.parse(_proteinController.text.trim()),
        carbs: int.parse(_carbsController.text.trim()),
        fat: int.parse(_fatController.text.trim()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: StrikrColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          border: Border(top: BorderSide(color: StrikrColors.border)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: StrikrColors.border,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Add a meal',
                    style: TextStyle(
                      color: StrikrColors.textPrimary,
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Add food details to update today’s totals.',
                    style: TextStyle(
                      color: StrikrColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Meal name',
                      hintText: 'e.g. Grilled chicken bowl',
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Enter a meal name'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedType,
                    decoration: const InputDecoration(labelText: 'Meal type'),
                    dropdownColor: StrikrColors.surfaceRaised,
                    items: _mealTypes
                        .map(
                          (type) =>
                              DropdownMenuItem(value: type, child: Text(type)),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => _selectedType = value);
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _caloriesController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Calories (kcal)',
                      suffixText: 'kcal',
                    ),
                    validator: _numberValidator,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _numberField(_proteinController, 'Protein'),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: _numberField(_carbsController, 'Carbs')),
                      const SizedBox(width: 10),
                      Expanded(child: _numberField(_fatController, 'Fat')),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _save,
                      child: const Text('Save meal'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
