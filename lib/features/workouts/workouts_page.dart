import 'package:material_ui/material_ui.dart';

import 'workout_detail_page.dart';

class WorkoutsPage extends StatelessWidget {
  const WorkoutsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Boxing Workouts'),
        backgroundColor: Colors.deepPurple[50],
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // === WORKOUT 1 ===
          _WorkoutCard(
            title: 'Beginner Shadow Boxing',
            rounds: 3,
            time: '3 min / round',
            color: Colors.green,
            icon: Icons.accessibility_new,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const WorkoutDetailPage(
                    title: 'Beginner Shadow Boxing',
                    rounds: 3,
                    roundMinutes: 3,
                    restSeconds: 60,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),

          // === WORKOUT 2 ===
          _WorkoutCard(
            title: 'Heavy Bag Session',
            rounds: 5,
            time: '3 min / round',
            color: Colors.orange,
            icon: Icons.fitness_center,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const WorkoutDetailPage(
                    title: 'Heavy Bag Session',
                    rounds: 5,
                    roundMinutes: 3,
                    restSeconds: 60,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),

          // === WORKOUT 3 ===
          _WorkoutCard(
            title: 'Speed & Footwork',
            rounds: 4,
            time: '2 min / round',
            color: Colors.blue,
            icon: Icons.directions_run,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const WorkoutDetailPage(
                    title: 'Speed & Footwork',
                    rounds: 4,
                    roundMinutes: 2,
                    restSeconds: 45,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),

          // === WORKOUT 4 ===
          _WorkoutCard(
            title: 'Full Body Cardio',
            rounds: 6,
            time: '3 min / round',
            color: Colors.red,
            icon: Icons.monitor_heart,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const WorkoutDetailPage(
                    title: 'Full Body Cardio',
                    rounds: 6,
                    roundMinutes: 3,
                    restSeconds: 30,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// === REUSABLE WORKOUT CARD WIDGET ===

class _WorkoutCard extends StatelessWidget {
  final String title;
  final int rounds;
  final String time;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;

  const _WorkoutCard({
    required this.title,
    required this.rounds,
    required this.time,
    required this.color,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$rounds Rounds • $time',
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}

// ==== DIET & NUTRITION PAGE ====

// === MEAL CARD WIDGET ===

// ===== PROFILE PAGE =====
