import 'package:material_ui/material_ui.dart';

import '../../theme/strikr_theme.dart';
import '../../widgets/fitness_ui.dart';
import 'workout_detail_page.dart';

class WorkoutsPage extends StatelessWidget {
  const WorkoutsPage({super.key});

  static const _plans = <_WorkoutPlan>[
    _WorkoutPlan(
      title: 'Beginner Shadow Boxing',
      rounds: 3,
      roundMinutes: 3,
      restSeconds: 60,
      icon: Icons.accessibility_new,
      level: 'FOUNDATION',
    ),
    _WorkoutPlan(
      title: 'Heavy Bag Session',
      rounds: 5,
      roundMinutes: 3,
      restSeconds: 60,
      icon: Icons.fitness_center,
      level: 'POWER',
    ),
    _WorkoutPlan(
      title: 'Speed & Footwork',
      rounds: 4,
      roundMinutes: 2,
      restSeconds: 45,
      icon: Icons.directions_run,
      level: 'AGILITY',
    ),
    _WorkoutPlan(
      title: 'Full Body Cardio',
      rounds: 6,
      roundMinutes: 3,
      restSeconds: 30,
      icon: Icons.monitor_heart,
      level: 'CONDITIONING',
    ),
  ];

  void _openPlan(BuildContext context, _WorkoutPlan plan) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => WorkoutDetailPage(
          title: plan.title,
          rounds: plan.rounds,
          roundMinutes: plan.roundMinutes,
          restSeconds: plan.restSeconds,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: StrikrColors.background,
      appBar: AppBar(
        title: const Text('Training Plans'),
        backgroundColor: Colors.transparent,
      ),
      body: FitnessScreenBackground(
        child: SafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 700;
              final horizontalPadding = constraints.maxWidth >= 1000
                  ? (constraints.maxWidth - 920) / 2
                  : 20.0;
              return ListView(
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  8,
                  horizontalPadding,
                  32,
                ),
                children: [
                  const Text(
                    'SHOW UP. PUT IN THE ROUNDS.',
                    style: TextStyle(
                      color: StrikrColors.accent,
                      fontSize: 11,
                      letterSpacing: 1.8,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 9),
                  const Text(
                    'Make every round count.',
                    style: TextStyle(
                      color: StrikrColors.textPrimary,
                      fontSize: 27,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Pick a session, find your rhythm, and get to work.',
                    style: TextStyle(
                      color: StrikrColors.textSecondary,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'YOUR WORKOUTS',
                          style: TextStyle(
                            color: StrikrColors.textPrimary,
                            fontSize: 14,
                            letterSpacing: 1.1,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        '${_plans.length} PLANS',
                        style: const TextStyle(
                          color: StrikrColors.textSecondary,
                          fontSize: 11,
                          letterSpacing: 1,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 13),
                  if (wide)
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _plans.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 14,
                            mainAxisExtent: 162,
                          ),
                      itemBuilder: (context, index) => _WorkoutCard(
                        plan: _plans[index],
                        onTap: () => _openPlan(context, _plans[index]),
                      ),
                    )
                  else
                    ..._plans.map(
                      (plan) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _WorkoutCard(
                          plan: plan,
                          onTap: () => _openPlan(context, plan),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _WorkoutPlan {
  final String title;
  final int rounds;
  final int roundMinutes;
  final int restSeconds;
  final IconData icon;
  final String level;

  const _WorkoutPlan({
    required this.title,
    required this.rounds,
    required this.roundMinutes,
    required this.restSeconds,
    required this.icon,
    required this.level,
  });
}

class _WorkoutCard extends StatelessWidget {
  final _WorkoutPlan plan;
  final VoidCallback onTap;

  const _WorkoutCard({required this.plan, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final totalMinutes =
        plan.rounds * plan.roundMinutes +
        ((plan.rounds - 1) * plan.restSeconds / 60).ceil();
    return Semantics(
      button: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: FitnessCard(
            padding: const EdgeInsets.all(17),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: StrikrColors.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: Icon(plan.icon, color: StrikrColors.accent, size: 25),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        plan.level,
                        style: const TextStyle(
                          color: StrikrColors.accent,
                          fontSize: 9,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        plan.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: StrikrColors.textPrimary,
                          fontSize: 16,
                          height: 1.2,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 9),
                      Wrap(
                        spacing: 7,
                        runSpacing: 5,
                        children: [
                          _PlanTag('${plan.rounds} rounds'),
                          _PlanTag('$totalMinutes min'),
                          _PlanTag('${plan.restSeconds}s rest'),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.arrow_forward_rounded,
                  color: StrikrColors.accent,
                  size: 21,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PlanTag extends StatelessWidget {
  final String label;

  const _PlanTag(this.label);

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        color: StrikrColors.textSecondary,
        fontSize: 10,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
