import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProgressPage extends StatefulWidget {
  const ProgressPage({super.key});

  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends State<ProgressPage> {
  List<double> _weeklyWorkouts = [0, 0, 0, 0, 0, 0, 0];
  final List<String> _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  int _totalWorkouts = 0;
  int _currentStreak = 0;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;

    setState(() {
      _totalWorkouts = prefs.getInt('workouts_completed') ?? 0;
      _currentStreak = prefs.getInt('current_streak') ?? 0;

      for (int i = 0; i < 7; i++) {
        _weeklyWorkouts[i] = prefs.getDouble('day_$i') ?? 0;
      }
    });
  }

  Future<void> _addSampleData() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _weeklyWorkouts = [1.0, 2.0, 1.5, 3.0, 2.5, 4.0, 1.0];
      _totalWorkouts = 15;
      _currentStreak = 7;
    });

    for (int i = 0; i < 7; i++) {
      await prefs.setDouble('day_$i', _weeklyWorkouts[i]);
    }
    await prefs.setInt('workouts_completed', _totalWorkouts);
    await prefs.setInt('current_streak', _currentStreak);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('📊 Sample progress data added!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('📈 My Progress'),
        backgroundColor: Colors.deepPurple[50],
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // === STATS CARDS ===
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  icon: Icons.fitness_center,
                  title: 'Total',
                  value: '$_totalWorkouts',
                  unit: 'Workouts',
                  color: Colors.deepPurple,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  icon: Icons.local_fire_department,
                  title: 'Streak',
                  value: '$_currentStreak',
                  unit: 'Days 🔥',
                  color: Colors.orangeAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // === WEEKLY CHART ===
          _buildChartCard(),
          const SizedBox(height: 24),

          // === QUICK TIPS ===
          _buildTipsCard(),
          const SizedBox(height: 24),

          // === SAMPLE DATA BUTTON (for testing) ===
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _addSampleData,
              icon: const Icon(Icons.insights),
              label: const Text('Load Sample Data (Preview)'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                backgroundColor: Colors.grey[200],
                foregroundColor: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required String unit,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(unit, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _buildChartCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '📊 Weekly Activity',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          SizedBox(height: 200, child: _buildBarChart()),
        ],
      ),
    );
  }

  Widget _buildBarChart() {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: _days.length,
      separatorBuilder: (_, _) => const SizedBox(width: 16),
      itemBuilder: (context, index) {
        final value = _weeklyWorkouts[index];
        final maxHeight = 150.0;
        final barHeight = value * 40;

        return Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Container(
              width: 30,
              height: barHeight.clamp(20, maxHeight),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: value > 0
                      ? [Colors.deepPurple, Colors.deepPurple[300]!]
                      : [Colors.grey[300]!, Colors.grey[200]!],
                ),
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _days[index],
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
            ),
            Text(
              value.toStringAsFixed(0),
              style: TextStyle(fontSize: 10, color: Colors.grey[600]),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTipsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '💡 Keep Going!',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          ),
          SizedBox(height: 8),
          Text(
            '• Consistency beats intensity\n• Rest days are still progress days\n• Small steps add up to big results',
            style: TextStyle(fontSize: 13, height: 1.6, color: Colors.black87),
          ),
        ],
      ),
    );
  }
}
// ==== WORKOUT SCHEDULE PAGE ====

// ==== LIVE WORKOUT CLASSES PAGE ====
