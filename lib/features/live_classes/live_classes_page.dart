import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
    if (!mounted) return;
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
    final toSave = allClasses
        .map(
          (c) =>
              '${c['title']}|||${c['instructor']}|||${c['date']}|||${c['time']}|||${c['link']}|||${c['status']}',
        )
        .toList();
    await prefs.setStringList(_classesKey, toSave);
  }

  void _showAddClassDialog() {
    final titleController = TextEditingController();
    final dateController = TextEditingController();
    final timeController = TextEditingController();
    final linkController = TextEditingController();

    showDialog<void>(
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
    ).whenComplete(() {
      titleController.dispose();
      dateController.dispose();
      timeController.dispose();
      linkController.dispose();
    });
  }

  void _deleteClass(Map<String, dynamic> classData, bool isUpcoming) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('🗑️ Delete Class'),
        content: const Text('Remove this class from the schedule?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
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
        const SnackBar(
          content: Text('🔗 No link available yet. Check back soon!'),
        ),
      );
      return;
    }
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('🎬 Opening: $link')));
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
              icon: const Icon(
                Icons.add_circle,
                color: Colors.deepPurple,
                size: 28,
              ),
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
              gradient: LinearGradient(
                colors: [Colors.deepPurple, Colors.deepPurple[700]!],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '🎬 Live Workouts',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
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
              : Column(
                  children: _upcomingClasses
                      .map((c) => _buildClassCard(c, true))
                      .toList(),
                ),
          const SizedBox(height: 32),

          // === PAST / RECORDED ===
          const Text(
            '⚪ Watch Later',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _pastClasses.isEmpty
              ? _buildEmptyState(
                  'No recorded classes yet. Join your first live session! 💪',
                )
              : Column(
                  children: _pastClasses
                      .map((c) => _buildClassCard(c, false))
                      .toList(),
                ),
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
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.grey[600]),
      ),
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
        border: isUpcoming
            ? Border.all(color: Colors.deepPurple, width: 2)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  classData['title'],
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (_isAdmin)
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.redAccent,
                    size: 20,
                  ),
                  onPressed: () => _deleteClass(classData, isUpcoming),
                ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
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
              Text(
                classData['instructor'],
                style: const TextStyle(fontSize: 13),
              ),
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
              icon: Icon(
                isUpcoming ? Icons.video_call : Icons.play_circle,
                size: 18,
              ),
              label: Text(isUpcoming ? 'Join Live' : 'Watch Now'),
              style: ElevatedButton.styleFrom(
                backgroundColor: isUpcoming
                    ? Colors.deepPurple
                    : Colors.grey[700],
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
