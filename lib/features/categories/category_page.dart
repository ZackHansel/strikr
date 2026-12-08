import 'package:material_ui/material_ui.dart';

class CategoryPage extends StatefulWidget {
  const CategoryPage({super.key});

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Category"), centerTitle: true),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                _buildTabButton("Schedule", 0),
                const SizedBox(width: 10),
                _buildTabButton("Diet Calculator", 1),
                const SizedBox(width: 10),
                _buildTabButton("BMI Calculator", 2),
                const SizedBox(width: 10),
                _buildTabButton("Nutrition Plan", 3),
              ],
            ),
          ),
          const Divider(),
          Expanded(child: _buildPageContent()),
        ],
      ),
    );
  }

  Widget _buildTabButton(String title, int index) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: selectedIndex == index
            ? Colors.blue
            : Colors.grey[300],
        foregroundColor: selectedIndex == index ? Colors.white : Colors.black,
      ),
      onPressed: () {
        setState(() {
          selectedIndex = index;
        });
      },
      child: Text(title),
    );
  }

  Widget _buildPageContent() {
    switch (selectedIndex) {
      case 0:
        return const ScheduleTab();
      case 1:
        return const DietTab();
      case 2:
        return const BmiTab();
      case 3:
        return const NutritionPlanTab();
      default:
        return const SizedBox();
    }
  }
}

// 🟢 SCHEDULE TAB
class ScheduleTab extends StatefulWidget {
  const ScheduleTab({super.key});

  @override
  State<ScheduleTab> createState() => _ScheduleTabState();
}

class _ScheduleTabState extends State<ScheduleTab> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _timeController = TextEditingController();
  List<Map<String, String>> scheduleList = [];

  @override
  void dispose() {
    _titleController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Text(
            "Workout Schedule",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: "Workout Name",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _timeController,
            decoration: const InputDecoration(
              labelText: "Time",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              if (_titleController.text.isNotEmpty &&
                  _timeController.text.isNotEmpty) {
                setState(() {
                  scheduleList.add({
                    "title": _titleController.text,
                    "time": _timeController.text,
                  });
                });
                _titleController.clear();
                _timeController.clear();
              }
            },
            child: const Text("Add Schedule"),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: ListView.builder(
              itemCount: scheduleList.length,
              itemBuilder: (context, index) {
                return Card(
                  child: ListTile(
                    title: Text(scheduleList[index]["title"]!),
                    subtitle: Text(scheduleList[index]["time"]!),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () {
                        setState(() {
                          scheduleList.removeAt(index);
                        });
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// 🟡 DIET CALCULATOR TAB
class DietTab extends StatefulWidget {
  const DietTab({super.key});

  @override
  State<DietTab> createState() => _DietTabState();
}

class _DietTabState extends State<DietTab> {
  final TextEditingController _foodController = TextEditingController();
  final TextEditingController _calorieController = TextEditingController();
  final TextEditingController _proteinController = TextEditingController();
  final TextEditingController _carbsController = TextEditingController();
  final TextEditingController _fatController = TextEditingController();

  final List<Map<String, dynamic>> _foods = [];
  int _totalCalories = 0;
  int _totalProtein = 0;
  int _totalCarbs = 0;
  int _totalFat = 0;

  static const int _dailyCalorieGoal = 2000;
  static const int _dailyProteinGoal = 150;
  static const int _dailyCarbsGoal = 250;
  static const int _dailyFatGoal = 65;

  @override
  void dispose() {
    _foodController.dispose();
    _calorieController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    super.dispose();
  }

  void _calculateTotals() {
    _totalCalories = 0;
    _totalProtein = 0;
    _totalCarbs = 0;
    _totalFat = 0;
    for (var food in _foods) {
      _totalCalories += food['calories'] as int;
      _totalProtein += food['protein'] as int;
      _totalCarbs += food['carbs'] as int;
      _totalFat += food['fat'] as int;
    }
  }

  void _addFood() {
    final name = _foodController.text.trim();
    final calories = int.tryParse(_calorieController.text) ?? 0;
    final protein = int.tryParse(_proteinController.text) ?? 0;
    final carbs = int.tryParse(_carbsController.text) ?? 0;
    final fat = int.tryParse(_fatController.text) ?? 0;

    if (name.isEmpty || calories == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter food name and calories')),
      );
      return;
    }

    setState(() {
      _foods.insert(0, {
        'name': name,
        'calories': calories,
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
      });
      _calculateTotals();
    });

    _foodController.clear();
    _calorieController.clear();
    _proteinController.clear();
    _carbsController.clear();
    _fatController.clear();
  }

  void _deleteFood(int index) {
    setState(() {
      _foods.removeAt(index);
      _calculateTotals();
    });
  }

  Widget _buildMacroProgress(String label, int value, int goal, Color color) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
              Text('$value / $goal g'),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (value / goal).clamp(0.0, 1.0),
              minHeight: 8,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.deepPurple[50],
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Daily Calories',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Text('$_totalCalories / $_dailyCalorieGoal kcal'),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: (_totalCalories / _dailyCalorieGoal).clamp(0.0, 1.0),
                  minHeight: 12,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Colors.deepPurple,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Daily Macros',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              _buildMacroProgress(
                'Protein',
                _totalProtein,
                _dailyProteinGoal,
                Colors.blue,
              ),
              _buildMacroProgress(
                'Carbohydrates',
                _totalCarbs,
                _dailyCarbsGoal,
                Colors.orange,
              ),
              _buildMacroProgress('Fat', _totalFat, _dailyFatGoal, Colors.pink),
            ],
          ),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _foodController,
          decoration: const InputDecoration(
            labelText: "Food Name",
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _calorieController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: "Calories (kcal)*",
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _proteinController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Protein (g)",
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _carbsController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Carbs (g)",
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _fatController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Fat (g)",
                  border: OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: _addFood,
          child: const Text("+ Add to Today's Log"),
        ),
        const SizedBox(height: 20),
        const Text(
          "Today's Food",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        _foods.isEmpty
            ? const Text(
                "No food logged yet. Add your first meal above! 🍎",
                style: TextStyle(color: Colors.grey),
              )
            : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _foods.length,
                itemBuilder: (context, index) {
                  final food = _foods[index];
                  return ListTile(
                    title: Text(food['name']),
                    subtitle: Text(
                      "${food['calories']} kcal | P:${food['protein']}g C:${food['carbs']}g F:${food['fat']}g",
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.close, color: Colors.redAccent),
                      onPressed: () => _deleteFood(index),
                    ),
                  );
                },
              ),
      ],
    );
  }
}

// 🔵 BMI CALCULATOR TAB
class BmiTab extends StatefulWidget {
  const BmiTab({super.key});

  @override
  State<BmiTab> createState() => _BmiTabState();
}

class _BmiTabState extends State<BmiTab> {
  final TextEditingController heightController = TextEditingController();
  final TextEditingController weightController = TextEditingController();
  double? bmiResult;
  String status = "";

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const Text(
            "BMI Calculator",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 30),
          TextField(
            controller: heightController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: "Height (cm)",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: weightController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: "Weight (kg)",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 30),
          ElevatedButton(
            onPressed: () {
              double heightCm = double.tryParse(heightController.text) ?? 0;
              double weightKg = double.tryParse(weightController.text) ?? 0;
              if (heightCm > 0 && weightKg > 0) {
                double heightM = heightCm / 100;
                bmiResult = weightKg / (heightM * heightM);
                if (bmiResult! < 18.5) {
                  status = "Underweight";
                } else if (bmiResult! < 25) {
                  status = "Normal ✅";
                } else if (bmiResult! < 30) {
                  status = "Overweight";
                } else {
                  status = "Obese";
                }
                setState(() {});
              }
            },
            child: const Text("Calculate BMI"),
          ),
          const SizedBox(height: 30),
          if (bmiResult != null)
            Column(
              children: [
                Text(
                  "Your BMI: ${bmiResult!.toStringAsFixed(2)}",
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(status, style: const TextStyle(fontSize: 18)),
              ],
            ),
        ],
      ),
    );
  }
}

// 🟢 NUTRITION PLAN TAB
class NutritionPlanTab extends StatelessWidget {
  const NutritionPlanTab({super.key});

  @override
  Widget build(BuildContext context) {
    List<Map<String, String>> planList = [
      {"title": "Breakfast", "detail": "Oatmeal + Banana + Egg + Milk"},
      {"title": "Lunch", "detail": "Brown Rice + Chicken Breast + Vegetables"},
      {"title": "Snack", "detail": "Yogurt / Apple / Nuts"},
      {"title": "Dinner", "detail": "Sweet Potato + Fish + Broccoli"},
    ];

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Daily Nutrition Plan",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: ListView.builder(
              itemCount: planList.length,
              itemBuilder: (context, index) {
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          planList[index]["title"]!,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(planList[index]["detail"]!),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
