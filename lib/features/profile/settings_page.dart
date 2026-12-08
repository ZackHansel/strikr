import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _darkMode = false;
  bool _notifications = true;
  static const String _darkModeKey = 'dark_mode';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _darkMode = prefs.getBool(_darkModeKey) ?? false;
    });
  }

  Future<void> _toggleDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, value);
    if (!mounted) return;
    setState(() {
      _darkMode = value;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(value ? '🌙 Dark mode ON' : '☀️ Light mode ON'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('⚙️ Settings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // === APP INFO ===
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF6A5ACD), Color(0xFF483D8B)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              children: [
                Text(
                  '⚡ Zenixx Fitness',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Version 1.0.0',
                  style: TextStyle(fontSize: 12, color: Colors.white70),
                ),
                SizedBox(height: 12),
                Text(
                  'Built with 💪 by you',
                  style: TextStyle(fontSize: 14, color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // === APPEARANCE ===
          const Text(
            '🎨 Appearance',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            title: const Text('🌙 Dark Mode'),
            subtitle: const Text('Switch to dark theme'),
            value: _darkMode,
            onChanged: _toggleDarkMode,
            activeThumbColor: const Color(0xFF6A5ACD),
          ),
          const Divider(),
          SwitchListTile(
            title: const Text('🔔 Notifications'),
            subtitle: const Text('Receive workout reminders'),
            value: _notifications,
            onChanged: (value) {
              setState(() {
                _notifications = value;
              });
            },
            activeThumbColor: const Color(0xFF6A5ACD),
          ),
          const SizedBox(height: 32),

          // === ABOUT ===
          const Text(
            '💡 Quick Tips',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          const ListTile(
            leading: Icon(Icons.lightbulb, color: Colors.amber),
            title: Text('Consistency is key'),
            subtitle: Text('Small steps every day add up!'),
          ),
          const ListTile(
            leading: Icon(Icons.favorite, color: Colors.redAccent),
            title: Text('Listen to your body'),
            subtitle: Text('Rest days are progress too'),
          ),
          const SizedBox(height: 40),

          // === CREDIT ===
          const Center(
            child: Text(
              '✨ Thank you for building with me ✨',
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}
