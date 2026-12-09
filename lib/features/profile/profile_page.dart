import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'progress_page.dart';
import 'settings_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, this.onSignOut});

  final VoidCallback? onSignOut;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  int _workoutsCompleted = 0;
  int _currentStreak = 0;
  DateTime? _lastWorkoutDate;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _workoutsCompleted = prefs.getInt('workouts_completed') ?? 0;
      _currentStreak = prefs.getInt('current_streak') ?? 0;
      final lastDateStr = prefs.getString('last_workout_date');
      if (lastDateStr != null) {
        _lastWorkoutDate = DateTime.parse(lastDateStr);
      }
    });
  }

  Future<void> _incrementWorkouts() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);

    if (_lastWorkoutDate != null) {
      final lastOnly = DateTime(
        _lastWorkoutDate!.year,
        _lastWorkoutDate!.month,
        _lastWorkoutDate!.day,
      );
      if (todayOnly.difference(lastOnly).inDays == 0) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Already logged today! Great job! 💪'),
            ),
          );
        }
        return;
      }
    }

    int newStreak = 1;
    if (_lastWorkoutDate != null) {
      final lastOnly = DateTime(
        _lastWorkoutDate!.year,
        _lastWorkoutDate!.month,
        _lastWorkoutDate!.day,
      );
      final diff = todayOnly.difference(lastOnly).inDays;
      if (diff == 1) {
        newStreak = _currentStreak + 1;
      }
    }

    setState(() {
      _workoutsCompleted++;
      _currentStreak = newStreak;
      _lastWorkoutDate = todayOnly;
    });

    await prefs.setInt('workouts_completed', _workoutsCompleted);
    await prefs.setInt('current_streak', _currentStreak);
    await prefs.setString('last_workout_date', todayOnly.toIso8601String());

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('🎉 Workout logged! Keep it up!')),
      );
    }
  }

  bool _isBadgeUnlocked(int requirement) {
    return _workoutsCompleted >= requirement;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        backgroundColor: Colors.deepPurple[50],
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.deepPurple),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Settings coming soon! ⚙️')),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Column(
            children: [
              Stack(
                children: [
                  const CircleAvatar(
                    radius: 60,
                    backgroundColor: Color(0xFFD1C4E9),
                    child: Icon(
                      Icons.person,
                      size: 70,
                      color: Colors.deepPurple,
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: Colors.deepPurple,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Fitness Champion',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Zenixx Fitness Member',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 24),
            ],
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _StatCard(number: '$_workoutsCompleted', label: 'Workouts'),
              _StatCard(number: '$_currentStreak', label: 'Day Streak'),
              _StatCard(
                number: '${_workoutsCompleted * 15}',
                label: 'Mins Trained',
              ),
            ],
          ),
          const SizedBox(height: 32),

          const Text(
            '🏅 Achievements',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 90,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _BadgeCard(
                  icon: Icons.emoji_events,
                  label: 'First Step',
                  unlocked: _isBadgeUnlocked(1),
                ),
                _BadgeCard(
                  icon: Icons.local_fire_department,
                  label: '7-Day Streak',
                  unlocked: _isBadgeUnlocked(7),
                ),
                _BadgeCard(
                  icon: Icons.workspace_premium,
                  label: '30 Days',
                  unlocked: _isBadgeUnlocked(30),
                ),
                _BadgeCard(
                  icon: Icons.star,
                  label: 'Legend',
                  unlocked: _isBadgeUnlocked(100),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _incrementWorkouts,
              icon: const Icon(Icons.add_task),
              label: const Text('I Finished a Workout! 🥊'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          const Text(
            '📋 Account',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _ProfileOption(
            icon: Icons.person_outline,
            title: 'Edit Profile',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Edit Profile coming soon!')),
              );
            },
          ),
          _ProfileOption(
            icon: Icons.show_chart,
            title: 'Progress History',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProgressPage()),
              );
            },
          ),
          _ProfileOption(
            icon: Icons.notifications_outlined,
            title: 'Notifications',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Notifications coming soon!')),
              );
            },
          ),
          _ProfileOption(
            icon: Icons.settings_outlined,
            title: 'Settings',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsPage()),
              );
            },
          ),
          _ProfileOption(
            icon: Icons.help_outline,
            title: 'Help & Support',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Help & Support coming soon!')),
              );
            },
          ),

          const SizedBox(height: 40),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: widget.onSignOut,
              icon: const Icon(Icons.logout, color: Colors.redAccent),
              label: const Text(
                'Log Out',
                style: TextStyle(color: Colors.redAccent),
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: const BorderSide(color: Colors.redAccent),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String number;
  final String label;
  const _StatCard({required this.number, required this.label});
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          number,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 14, color: Colors.grey[600])),
      ],
    );
  }
}

class _BadgeCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool unlocked;
  const _BadgeCard({
    required this.icon,
    required this.label,
    required this.unlocked,
  });
  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: unlocked ? 1 : 0.4,
      child: Card(
        margin: const EdgeInsets.only(right: 12),
        child: Container(
          width: 80,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Column(
            children: [
              Icon(
                icon,
                color: unlocked ? Colors.deepPurple : Colors.grey,
                size: 28,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: unlocked ? Colors.deepPurple : Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  const _ProfileOption({
    required this.icon,
    required this.title,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Colors.deepPurple),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
    );
  }
}

// ===== LOGIN PAGE =====
