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
                _buildTabButton("BMI Calculator", 1),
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
        return const BmiTab();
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
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            "BMI Calculator",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 30),
          TextField(
            controller: heightController,
            keyboardType: TextInputType.number,
            scrollPadding: const EdgeInsets.only(bottom: 120),
            decoration: const InputDecoration(
              labelText: "Height (cm)",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: weightController,
            keyboardType: TextInputType.number,
            scrollPadding: const EdgeInsets.only(bottom: 120),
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
