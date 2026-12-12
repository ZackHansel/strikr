import 'package:material_ui/material_ui.dart';

import '../features/boxing/boxing_trainer_page.dart';
import '../features/boxing/boxing_classes_page.dart';
import '../features/categories/category_page.dart';
import '../features/chat/chat_page.dart';
import '../features/food/food_log_page.dart';
import '../features/food/nutrition_plan_page.dart';
import '../features/home/home_dashboard_page.dart';
import '../features/live_classes/live_classes_page.dart';
import '../features/profile/profile_page.dart';
import '../features/workouts/gym_log_page.dart';
import '../features/workouts/strength_training_page.dart';
import '../features/workouts/workouts_page.dart';
import '../theme/strikr_theme.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key, this.onSignOut});

  final VoidCallback? onSignOut;

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  // Keep the five primary destinations easy to reach from the bottom bar.
  static const int _home = 0;
  static const int _boxing = 1;
  static const int _food = 2;
  static const int _gym = 3;
  static const int _profile = 4;

  int _selectedIndex = _home;
  final ValueNotifier<int> _weeklyActivityCount = ValueNotifier<int>(0);

  void _navigateTo(int index) {
    if (_selectedIndex == index) return;
    setState(() => _selectedIndex = index);
  }

  @override
  void dispose() {
    _weeklyActivityCount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<void>(
      canPop: _selectedIndex == _home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _selectedIndex != _home) _navigateTo(_home);
      },
      child: Scaffold(
        backgroundColor: StrikrColors.background,
        body: IndexedStack(
          index: _selectedIndex,
          children: [
            HomeDashboardPage(
              weeklyActivityCount: _weeklyActivityCount,
              onOpenBoxingClasses: () => Navigator.push<void>(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const BoxingClassesPage(),
                ),
              ),
              onOpenNutritionPlan: () => Navigator.push<void>(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const NutritionPlanPage(),
                ),
              ),
              onOpenStrengthTraining: () => Navigator.push<void>(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const StrengthTrainingPage(),
                ),
              ),
              onOpenProfile: () => _navigateTo(_profile),
              onOpenChat: () => Navigator.push<void>(
                context,
                MaterialPageRoute<void>(builder: (_) => const ChatPage()),
              ),
              onOpenLiveClasses: () => Navigator.push<void>(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const LiveClassesPage(),
                ),
              ),
              onOpenTools: () => Navigator.push<void>(
                context,
                MaterialPageRoute<void>(builder: (_) => const CategoryPage()),
              ),
            ),
            const BoxingTrainerPage(),
            const FoodLogPage(),
            GymLogPage(
              onStartWorkout: () => Navigator.push<void>(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const WorkoutsPage(),
                ),
              ),
              onActivityCountChanged: (count) =>
                  _weeklyActivityCount.value = count,
            ),
            ProfilePage(onSignOut: widget.onSignOut),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: _navigateTo,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.sports_mma_outlined),
              selectedIcon: Icon(Icons.sports_mma_rounded),
              label: 'Boxing',
            ),
            NavigationDestination(
              icon: Icon(Icons.restaurant_outlined),
              selectedIcon: Icon(Icons.restaurant_rounded),
              label: 'Food',
            ),
            NavigationDestination(
              icon: Icon(Icons.fitness_center_outlined),
              selectedIcon: Icon(Icons.fitness_center_rounded),
              label: 'Gym',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
