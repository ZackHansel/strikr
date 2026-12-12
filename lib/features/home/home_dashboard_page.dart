import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/strikr_theme.dart';
import '../../widgets/fitness_ui.dart';

class HomeDashboardPage extends StatelessWidget {
  final ValueListenable<int> weeklyActivityCount;
  final VoidCallback onOpenBoxingClasses;
  final VoidCallback onOpenNutritionPlan;
  final VoidCallback onOpenStrengthTraining;
  final VoidCallback onOpenProfile;
  final VoidCallback onOpenChat;
  final VoidCallback onOpenLiveClasses;
  final VoidCallback onOpenTools;

  const HomeDashboardPage({
    super.key,
    required this.weeklyActivityCount,
    required this.onOpenBoxingClasses,
    required this.onOpenNutritionPlan,
    required this.onOpenStrengthTraining,
    required this.onOpenProfile,
    required this.onOpenChat,
    required this.onOpenLiveClasses,
    required this.onOpenTools,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final date = '${months[now.month - 1]} ${now.day}';

    return FitnessScreenBackground(
      child: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _TopBar(date: date, onProfile: onOpenProfile),
                  const SizedBox(height: 26),
                  const Text(
                    'Show up. Get stronger.',
                    style: TextStyle(
                      color: StrikrColors.textPrimary,
                      fontSize: 30,
                      height: 1.12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Small wins build your strongest self.',
                    style: TextStyle(
                      color: StrikrColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 22),
                  ValueListenableBuilder<int>(
                    valueListenable: weeklyActivityCount,
                    builder: (context, count, _) =>
                        _MetricsGrid(weeklyCount: count),
                  ),
                  const SizedBox(height: 22),
                  ValueListenableBuilder<int>(
                    valueListenable: weeklyActivityCount,
                    builder: (context, count, _) =>
                        _WeeklyProgressCard(weeklyCount: count),
                  ),
                  const SizedBox(height: 25),
                  const FitnessSectionHeader(title: 'Start training'),
                  const SizedBox(height: 12),
                  _FeatureCard(
                    icon: Icons.sports_mma_rounded,
                    title: 'Boxing Classes',
                    subtitle: 'Attack, defense, and footwork',
                    tag: 'LEARN',
                    onTap: onOpenBoxingClasses,
                  ),
                  const SizedBox(height: 10),
                  _FeatureCard(
                    icon: Icons.restaurant_rounded,
                    title: 'Nutrition Plan',
                    subtitle: 'A goal-based meal plan for today',
                    tag: 'NOURISH',
                    onTap: onOpenNutritionPlan,
                  ),
                  const SizedBox(height: 10),
                  _FeatureCard(
                    icon: Icons.fitness_center_rounded,
                    title: 'Strength Training',
                    subtitle: 'Push-ups, squats, and sit-ups',
                    tag: 'BUILD',
                    onTap: onOpenStrengthTraining,
                  ),
                  const SizedBox(height: 25),
                  const FitnessSectionHeader(title: 'Explore Zenixx'),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _QuickTile(
                          icon: Icons.chat_bubble_outline_rounded,
                          label: 'Chat',
                          onTap: onOpenChat,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _QuickTile(
                          icon: Icons.play_circle_outline_rounded,
                          label: 'Live Classes',
                          onTap: onOpenLiveClasses,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _QuickTile(
                          icon: Icons.grid_view_rounded,
                          label: 'More Tools',
                          onTap: onOpenTools,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _QuickTile(
                          icon: Icons.person_outline_rounded,
                          label: 'Profile',
                          onTap: onOpenProfile,
                        ),
                      ),
                    ],
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final String date;
  final VoidCallback onProfile;

  const _TopBar({required this.date, required this.onProfile});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: StrikrColors.accent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.bolt_rounded,
            color: StrikrColors.backgroundDeep,
            size: 27,
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'ZENIXX',
                style: TextStyle(
                  color: StrikrColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2.2,
                ),
              ),
              Text(
                'Today · $date',
                style: const TextStyle(
                  color: StrikrColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: onProfile,
          tooltip: 'Open profile',
          style: IconButton.styleFrom(
            backgroundColor: StrikrColors.surface,
            foregroundColor: StrikrColors.textPrimary,
            side: const BorderSide(color: StrikrColors.border),
          ),
          icon: const Icon(Icons.person_outline_rounded),
        ),
      ],
    );
  }
}

class _MetricsGrid extends StatelessWidget {
  final int weeklyCount;

  const _MetricsGrid({required this.weeklyCount});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _MetricCard(
            icon: Icons.local_fire_department_rounded,
            value: '$weeklyCount',
            label: 'Workouts this week',
          ),
        ),
        SizedBox(width: 11),
        Expanded(
          child: _MetricCard(
            icon: Icons.flag_rounded,
            value: '5',
            label: 'Weekly workout goal',
            suffix: ' sessions',
          ),
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final String suffix;

  const _MetricCard({
    required this.icon,
    required this.value,
    required this.label,
    this.suffix = '',
  });

  @override
  Widget build(BuildContext context) {
    return FitnessCard(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: StrikrColors.accent, size: 20),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: const TextStyle(
                  color: StrikrColors.textPrimary,
                  fontSize: 30,
                  height: 1,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                ),
              ),
              if (suffix.isNotEmpty)
                Flexible(
                  child: Text(
                    suffix,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: StrikrColors.textSecondary,
                      fontSize: 10,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            label,
            maxLines: 2,
            style: const TextStyle(
              color: StrikrColors.textSecondary,
              fontSize: 11,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyProgressCard extends StatelessWidget {
  final int weeklyCount;

  const _WeeklyProgressCard({required this.weeklyCount});

  @override
  Widget build(BuildContext context) {
    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return FitnessCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Weekly progress',
                  style: TextStyle(
                    color: StrikrColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              FitnessPill(
                label: '${weeklyCount.clamp(0, 5)} / 5 sessions',
                icon: Icons.flag_outlined,
              ),
            ],
          ),
          const SizedBox(height: 16),
          FitnessProgressBar(
            value: (weeklyCount / 5).clamp(0.0, 1.0).toDouble(),
            height: 8,
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              for (var i = 0; i < days.length; i++) ...[
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        width: 25,
                        height: 25,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: StrikrColors.surfaceRaised,
                          shape: BoxShape.circle,
                          border: Border.all(color: StrikrColors.border),
                        ),
                        child: const Icon(
                          Icons.remove_rounded,
                          color: StrikrColors.textSecondary,
                          size: 13,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        days[i],
                        style: const TextStyle(
                          color: StrikrColors.textSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Text(
            weeklyCount == 0
                ? 'Log a session to start your week.'
                : 'You’re building a strong weekly rhythm.',
            style: TextStyle(color: StrikrColors.textSecondary, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String tag;
  final VoidCallback onTap;

  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.tag,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: FitnessCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: StrikrColors.accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(icon, color: StrikrColors.accent, size: 24),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: StrikrColors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: StrikrColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 7),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  FitnessPill(label: tag),
                  const SizedBox(height: 5),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    color: StrikrColors.textSecondary,
                    size: 17,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: FitnessCard(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
          child: Row(
            children: [
              Icon(icon, color: StrikrColors.accent, size: 20),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: StrikrColors.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
