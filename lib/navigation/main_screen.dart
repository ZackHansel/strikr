import 'package:material_ui/material_ui.dart';

import '../features/boxing/boxing_trainer_page.dart';
import '../features/workouts/workouts_page.dart';
import '../features/chat/chat_page.dart';
import '../features/live_classes/live_classes_page.dart';
import '../features/categories/category_page.dart';
import '../features/profile/profile_page.dart';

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
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: "Boxing Trainer",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.fitness_center),
            label: "Workout",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.chat), label: "Chat"),
          BottomNavigationBarItem(icon: Icon(Icons.video_call), label: "Live"),
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant_menu),
            label: "Category",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }
}

// ===== HOME PAGE =====
