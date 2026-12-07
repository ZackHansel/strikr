import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'workout_detail.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'signup_page.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'boxing_trainer_page.dart';
import 'category_page.dart';



void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Zenixx Fitness',
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: ThemeMode.system,

      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'),
      ],

      home: const MainScreen(),
    );
  }
}





class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const BoxingTrainerPage(),
    const WorkoutsPage(),
    const ChatPage(),
    const LiveClassesPage(),
    const CategoryPage(),
    const ProfilePage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Boxing Trainer"),
          BottomNavigationBarItem(icon: Icon(Icons.fitness_center), label: "Workout"),
          BottomNavigationBarItem(icon: Icon(Icons.chat), label: "Chat"),
          BottomNavigationBarItem(icon: Icon(Icons.video_call), label: "Live"),
          BottomNavigationBarItem(icon: Icon(Icons.restaurant_menu), label: "Category"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }
}



// ===== HOME PAGE =====
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Zenixx Fitness'),
        backgroundColor: const Color.fromARGB(255, 49, 13, 104),
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.fromARGB(255, 89, 37, 156),
              Color.fromARGB(255, 186, 186, 186),
            ],
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/logo.png',
                  height: 200,
                  width: 200,
                ),
                const SizedBox(height: 24),
                const Text(
                  'Zenixx Fitness',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Train Hard. Eat Smart. Never Give Up.',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black54,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LoginPage(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.play_arrow),
                  label: const Text(
                    'Start Your Journey',
                    style: TextStyle(fontSize: 18),
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 40, vertical: 16),
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: const Color.fromARGB(255, 255, 0, 0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ===== WORKOUTS PAGE =====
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
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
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
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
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
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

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
            const SnackBar(content: Text('Already logged today! Great job! 💪')),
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
                      child: const Icon(Icons.camera_alt,
                          color: Colors.white, size: 20),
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
              _StatCard(number: '${_workoutsCompleted * 15}', label: 'Mins Trained'),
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
    onPressed: () {},
    icon: const Icon(Icons.logout, color: Colors.redAccent),
    label: const Text('Log Out', style: TextStyle(color: Colors.redAccent)),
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
    return Column(children: [
      Text(number, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.deepPurple)),
      const SizedBox(height: 4),
      Text(label, style: TextStyle(fontSize: 14, color: Colors.grey[600])),
    ]);
  }
}

class _BadgeCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool unlocked;
  const _BadgeCard({required this.icon, required this.label, required this.unlocked});
  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: unlocked ? 1 : 0.4,
      child: Card(margin: const EdgeInsets.only(right: 12), child: Container(
        width: 80, padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Column(children: [
          Icon(icon, color: unlocked ? Colors.deepPurple : Colors.grey, size: 28),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(fontSize: 11, color: unlocked ? Colors.deepPurple : Colors.grey), textAlign: TextAlign.center),
        ]),
      )),
    );
  }
}

class _ProfileOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  const _ProfileOption({required this.icon, required this.title, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return ListTile(leading: Icon(icon, color: Colors.deepPurple), title: Text(title), trailing: const Icon(Icons.chevron_right, color: Colors.grey), onTap: onTap, contentPadding: EdgeInsets.zero);
  }
}


// ===== LOGIN PAGE =====
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Welcome'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF3E5F5),
              Color(0xFFEDE7F6),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.fitness_center,
                size: 80,
                color: Colors.deepPurple,
              ),
              const SizedBox(height: 32),
              const Text(
                'Welcome Back!',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              TextField(
                decoration: InputDecoration(
                  hintText: 'Email',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.email, color: Colors.deepPurple),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 20),
              TextField(
                decoration: InputDecoration(
                  hintText: 'Password',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.lock, color: Colors.deepPurple),
                ),
                obscureText: true,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Welcome to Zenixx Fitness! 💪')),
                  );
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Log In',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SignUpPage()),
    );
  },
  child: const Text("Don't have an account? Sign Up"),
),

            ],
          ),
        ),
      ),
    );
  }
}
// ==== CHAT PAGE ====
class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  int _selectedTab = 0;
  final TextEditingController _communityController = TextEditingController();
  final TextEditingController _privateController = TextEditingController();
  final ScrollController _communityScroll = ScrollController();
  final ScrollController _privateScroll = ScrollController();
  
  List<Map<String, dynamic>> _communityMessages = [];
  List<Map<String, dynamic>> _privateMessages = [];
  
  static const String _communityKey = 'chat_community';
  static const String _privateKey = 'chat_private';
  static const String _adminName = 'Admin';
  String _currentUser = 'Guest';
  bool _isAdmin = false;
  
  // ✨ CHANGE THIS TO YOUR OWN SECRET PASSWORD
  static const String _adminPassword = 'Zack123four';

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  Future<void> _loadMessages() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      final savedCommunity = prefs.getStringList(_communityKey);
      if (savedCommunity != null) {
        _communityMessages = savedCommunity.map((msg) {
          final parts = msg.split('|||');
          return {'name': parts[0], 'text': parts[1], 'time': parts[2]};
        }).toList();
      }
      
      final savedPrivate = prefs.getStringList(_privateKey);
      if (savedPrivate != null) {
        _privateMessages = savedPrivate.map((msg) {
          final parts = msg.split('|||');
          return {'name': parts[0], 'text': parts[1], 'time': parts[2]};
        }).toList();
      }
    });
  }

  Future<void> _saveMessages() async {
    final prefs = await SharedPreferences.getInstance();
    
    await prefs.setStringList(
      _communityKey,
      _communityMessages.map((m) => '${m['name']}|||${m['text']}|||${m['time']}').toList(),
    );
    
    await prefs.setStringList(
      _privateKey,
      _privateMessages.map((m) => '${m['name']}|||${m['text']}|||${m['time']}').toList(),
    );
  }

  void _sendCommunity() {
    final text = _communityController.text.trim();
    if (text.isEmpty) return;
    final now = DateTime.now();
    final time = '${now.hour.toString().padLeft(2,'0')}:${now.minute.toString().padLeft(2,'0')}';
    
    setState(() {
      _communityMessages.add({'name': _currentUser, 'text': text, 'time': time});
    });
    _communityController.clear();
    _saveMessages();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_communityScroll.hasClients) {
        _communityScroll.animateTo(0, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  void _sendPrivate() {
    final text = _privateController.text.trim();
    if (text.isEmpty) return;
    final now = DateTime.now();
    final time = '${now.hour.toString().padLeft(2,'0')}:${now.minute.toString().padLeft(2,'0')}';
    
    setState(() {
      _privateMessages.add({'name': _currentUser, 'text': text, 'time': time});
    });
    _privateController.clear();
    _saveMessages();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_privateScroll.hasClients) {
        _privateScroll.animateTo(0, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  void _tryAdminLogin() {
    showDialog(
      context: context,
      builder: (context) {
        final controller = TextEditingController();
        return AlertDialog(
          title: const Text('🔐 Admin Login'),
          content: TextField(
            controller: controller,
            obscureText: true,
            decoration: const InputDecoration(hintText: 'Enter password...'),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            TextButton(
              onPressed: () {
                if (controller.text == _adminPassword) {
                  setState(() {
                    _isAdmin = true;
                    _currentUser = _adminName;
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('✅ Welcome, Admin!')),
                  );
                } else {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('❌ Wrong password')),
                  );
                }
              },
              child: const Text('Login'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMessageBubble(Map<String, dynamic> msg, bool isMe) {
    final isAdminMsg = msg['name'] == _adminName;
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: isMe
              ? Colors.deepPurple
              : (isAdminMsg ? Colors.deepPurple[100] : Colors.grey[200]),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isMe)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    msg['name'],
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: isAdminMsg ? Colors.deepPurple : Colors.black87,
                    ),
                  ),
                  if (isAdminMsg)
                    Container(
                      margin: const EdgeInsets.only(left: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                      decoration: const BoxDecoration(
                        color: Colors.deepPurple,
                        borderRadius: BorderRadius.all(Radius.circular(8)),
                      ),
                      child: const Text('ADMIN',
                          style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                    ),
                ],
              ),
            const SizedBox(height: 4),
            Text(msg['text'], style: TextStyle(color: isMe ? Colors.white : Colors.black87)),
            const SizedBox(height: 2),
            Text(msg['time'], style: TextStyle(fontSize: 10, color: isMe ? Colors.white70 : Colors.grey[600])),
          ],
        ),
      ),
    );
  }

  Widget _buildChatInput(TextEditingController controller, VoidCallback onSend) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, boxShadow: [
        BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4, offset: const Offset(0, -1))
      ]),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                decoration: InputDecoration(
                  hintText: 'Type a message...',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                  filled: true,
                  fillColor: Colors.grey[100],
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
                onSubmitted: (_) => onSend(),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              decoration: const BoxDecoration(color: Colors.deepPurple, shape: BoxShape.circle),
              child: IconButton(icon: const Icon(Icons.send, color: Colors.white), onPressed: onSend),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('💬 Community Chat'),
        backgroundColor: Colors.deepPurple[50],
        elevation: 0,
        actions: [
          // ✨ ONLY YOU see this button when you long-press the title!
          if (_isAdmin)
            IconButton(
              icon: const Icon(Icons.admin_panel_settings, color: Colors.deepPurple),
              onPressed: () {},
              tooltip: 'Admin Mode Active',
            ),
          if (!_isAdmin)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GestureDetector(
                onLongPress: _tryAdminLogin,
                child: const Icon(Icons.more_vert, color: Colors.transparent),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // === TABS ===
          Container(
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => setState(() => _selectedTab = 0),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: _selectedTab == 0 ? Colors.deepPurple[50] : Colors.transparent,
                    ),
                    child: Text('🌍 Everyone',
                        style: TextStyle(
                            color: _selectedTab == 0 ? Colors.deepPurple : Colors.grey,
                            fontWeight: FontWeight.bold)),
                  ),
                ),
                Expanded(
                  child: TextButton(
                    onPressed: () => setState(() => _selectedTab = 1),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: _selectedTab == 1 ? Colors.deepPurple[50] : Colors.transparent,
                    ),
                    child: Text('✉️ Message Admin',
                        style: TextStyle(
                            color: _selectedTab == 1 ? Colors.deepPurple : Colors.grey,
                            fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // === CHAT AREA ===
          Expanded(
            child: _selectedTab == 0
                ? _communityMessages.isEmpty
                    ? const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text('No messages yet. Be the first to say hello! 👋', style: TextStyle(color: Colors.grey)),
                      ]))
                    : ListView.builder(
                        controller: _communityScroll,
                        reverse: true,
                        padding: const EdgeInsets.all(16),
                        itemCount: _communityMessages.length,
                        itemBuilder: (context, i) {
                          final msg = _communityMessages[_communityMessages.length - 1 - i];
                          final isMe = msg['name'] == _currentUser;
                          return _buildMessageBubble(msg, isMe);
                        },
                      )
                : _privateMessages.isEmpty
                    ? const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Icon(Icons.email_outlined, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text('Send a private message to Admin ✉️', style: TextStyle(color: Colors.grey)),
                      ]))
                    : ListView.builder(
                        controller: _privateScroll,
                        reverse: true,
                        padding: const EdgeInsets.all(16),
                        itemCount: _privateMessages.length,
                        itemBuilder: (context, i) {
                          final msg = _privateMessages[_privateMessages.length - 1 - i];
                          final isMe = msg['name'] == _currentUser;
                          return _buildMessageBubble(msg, isMe);
                        },
                      ),
          ),

          // === INPUT AREA ===
          _selectedTab == 0
              ? _buildChatInput(_communityController, _sendCommunity)
              : _buildChatInput(_privateController, _sendPrivate),
        ],
      ),
    );
  }
}
// ==== PROGRESS CHARTS PAGE ====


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
          Text(
            unit,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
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
          SizedBox(
            height: 200,
            child: _buildBarChart(),
          ),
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
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green),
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
class LiveClassesPage extends StatefulWidget {
  const LiveClassesPage({super.key});

  @override
  State<LiveClassesPage> createState() => _LiveClassesPageState();
}

class _LiveClassesPageState extends State<LiveClassesPage> {
  final List<Map<String, dynamic>> _upcomingClasses = [];
  final List<Map<String, dynamic>> _pastClasses = [];
  static const String _classesKey = 'live_classes';
  static const String _adminName = 'Admin';
  final bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    _loadClasses();
  }

  Future<void> _loadClasses() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      final saved = prefs.getStringList(_classesKey);
      if (saved != null) {
        for (final item in saved) {
          final parts = item.split('|||');
          final classData = {
            'title': parts[0],
            'instructor': parts[1],
            'date': parts[2],
            'time': parts[3],
            'link': parts[4],
            'status': parts[5],
          };
          if (classData['status'] == 'upcoming') {
            _upcomingClasses.add(classData);
          } else {
            _pastClasses.add(classData);
          }
        }
      }
    });
  }

  Future<void> _saveClasses() async {
    final prefs = await SharedPreferences.getInstance();
    final allClasses = [..._upcomingClasses, ..._pastClasses];
    final toSave = allClasses.map((c) => 
      '${c['title']}|||${c['instructor']}|||${c['date']}|||${c['time']}|||${c['link']}|||${c['status']}'
    ).toList();
    await prefs.setStringList(_classesKey, toSave);
  }

  void _showAddClassDialog() {
    final titleController = TextEditingController();
    final dateController = TextEditingController();
    final timeController = TextEditingController();
    final linkController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('📹 Schedule New Class'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Class Name',
                  hintText: 'e.g., Morning Cardio',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: dateController,
                decoration: const InputDecoration(
                  labelText: 'Date',
                  hintText: 'e.g., Monday, Nov 25',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: timeController,
                decoration: const InputDecoration(
                  labelText: 'Time',
                  hintText: 'e.g., 7:00 AM',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: linkController,
                decoration: const InputDecoration(
                  labelText: 'Meeting Link',
                  hintText: 'Paste your Zoom/YouTube link here',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.isNotEmpty && 
                  dateController.text.isNotEmpty &&
                  timeController.text.isNotEmpty) {
                setState(() {
                  _upcomingClasses.insert(0, {
                    'title': titleController.text,
                    'instructor': _adminName,
                    'date': dateController.text,
                    'time': timeController.text,
                    'link': linkController.text,
                    'status': 'upcoming',
                  });
                });
                _saveClasses();
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('✅ Class scheduled!')),
                );
              }
            },
            child: const Text('Schedule'),
          ),
        ],
      ),
    );
  }

  void _deleteClass(Map<String, dynamic> classData, bool isUpcoming) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('🗑️ Delete Class'),
        content: const Text('Remove this class from the schedule?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              setState(() {
                if (isUpcoming) {
                  _upcomingClasses.remove(classData);
                } else {
                  _pastClasses.remove(classData);
                }
              });
              _saveClasses();
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _joinClass(Map<String, dynamic> classData) {
    final link = classData['link'] as String;
    if (link.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('🔗 No link available yet. Check back soon!')),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('🎬 Opening: $link')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('📹 Live Classes'),
        backgroundColor: Colors.deepPurple[50],
        elevation: 0,
        actions: [
          if (_isAdmin)
            IconButton(
              icon: const Icon(Icons.add_circle, color: Colors.deepPurple, size: 28),
              onPressed: _showAddClassDialog,
              tooltip: 'Schedule New Class',
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // === HEADER ===
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Colors.deepPurple, Colors.deepPurple[700]!]),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '🎬 Live Workouts',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                SizedBox(height: 8),
                Text(
                  'Join me live for cardio sessions! Can\'t make it? Watch later anytime 💪',
                  style: TextStyle(fontSize: 13, color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          // === UPCOMING CLASSES ===
          const Text(
            '🔵 Upcoming Classes',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _upcomingClasses.isEmpty
              ? _buildEmptyState('No upcoming classes yet. Check back soon! 📅')
              : Column(children: _upcomingClasses.map((c) => _buildClassCard(c, true)).toList()),
          const SizedBox(height: 32),

          // === PAST / RECORDED ===
          const Text(
            '⚪ Watch Later',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _pastClasses.isEmpty
              ? _buildEmptyState('No recorded classes yet. Join your first live session! 💪')
              : Column(children: _pastClasses.map((c) => _buildClassCard(c, false)).toList()),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(message, textAlign: TextAlign.center, style: TextStyle(color: Colors.grey[600])),
    );
  }

  Widget _buildClassCard(Map<String, dynamic> classData, bool isUpcoming) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
        border: isUpcoming ? Border.all(color: Colors.deepPurple, width: 2) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  classData['title'],
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              if (_isAdmin)
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                  onPressed: () => _deleteClass(classData, isUpcoming),
                ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isUpcoming ? Colors.deepPurple[100] : Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  isUpcoming ? '🔵 LIVE' : '⚪ RECORDED',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isUpcoming ? Colors.deepPurple : Colors.grey[600],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.person, size: 14, color: Colors.grey),
              const SizedBox(width: 6),
              Text(classData['instructor'], style: const TextStyle(fontSize: 13)),
              const SizedBox(width: 16),
              const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
              const SizedBox(width: 6),
              Text(classData['date'], style: const TextStyle(fontSize: 13)),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.access_time, size: 14, color: Colors.grey),
              const SizedBox(width: 6),
              Text(classData['time'], style: const TextStyle(fontSize: 13)),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _joinClass(classData),
              icon: Icon(isUpcoming ? Icons.video_call : Icons.play_circle, size: 18),
              label: Text(isUpcoming ? 'Join Live' : 'Watch Now'),
              style: ElevatedButton.styleFrom(
                backgroundColor: isUpcoming ? Colors.deepPurple : Colors.grey[700],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
// ==== SETTINGS PAGE ====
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
    setState(() {
      _darkMode = prefs.getBool(_darkModeKey) ?? false;
    });
  }

  Future<void> _toggleDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, value);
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
      appBar: AppBar(
        title: const Text('⚙️ Settings'),
      ),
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
