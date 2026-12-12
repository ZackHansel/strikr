import 'package:material_ui/material_ui.dart';

import '../../theme/strikr_theme.dart';
import '../../widgets/fitness_ui.dart';
import '../tutorials/tutorial_video_section.dart';

class StrengthTrainingPage extends StatefulWidget {
  const StrengthTrainingPage({super.key});

  @override
  State<StrengthTrainingPage> createState() => _StrengthTrainingPageState();
}

class _StrengthTrainingPageState extends State<StrengthTrainingPage> {
  String _level = 'Beginner';

  static const _exercises = <_StrengthExercise>[
    _StrengthExercise(
      name: 'Push-ups',
      icon: Icons.fitness_center_rounded,
      beginner: '2 sets × 8 reps',
      intermediate: '3 sets × 12 reps',
      advanced: '4 sets × 15 reps',
      storagePath: 'tutorial_videos/strength/push-ups',
    ),
    _StrengthExercise(
      name: 'Squats',
      icon: Icons.directions_walk_rounded,
      beginner: '2 sets × 12 reps',
      intermediate: '3 sets × 15 reps',
      advanced: '4 sets × 20 reps',
      storagePath: 'tutorial_videos/strength/squats',
    ),
    _StrengthExercise(
      name: 'Sit-ups',
      icon: Icons.accessibility_new_rounded,
      beginner: '2 sets × 10 reps',
      intermediate: '3 sets × 15 reps',
      advanced: '4 sets × 20 reps',
      storagePath: 'tutorial_videos/strength/sit-ups',
    ),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: StrikrColors.background,
        appBar: AppBar(title: const Text('Strength Training')),
        body: FitnessScreenBackground(
          child: SafeArea(
            top: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: [
                const Text(
                  'YOUR FULL-BODY ROUTINE',
                  style: TextStyle(
                    color: StrikrColors.accent,
                    fontSize: 11,
                    letterSpacing: 1.6,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Build strength one rep at a time.',
                  style: TextStyle(
                    color: StrikrColors.textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'Complete push-ups, squats, and sit-ups in order. Choose a level that feels right today.',
                  style: TextStyle(
                    color: StrikrColors.textSecondary,
                    fontSize: 13,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 18),
                FitnessCard(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Difficulty level',
                        style: TextStyle(
                          color: StrikrColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final level in const [
                            'Beginner',
                            'Intermediate',
                            'Advanced',
                          ])
                            ChoiceChip(
                              key: Key('strength-level-${level.toLowerCase()}'),
                              label: Text(level),
                              selected: _level == level,
                              onSelected: (_) => setState(() => _level = level),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                for (var i = 0; i < _exercises.length; i++) ...[
                  _ExerciseCard(
                    number: i + 1,
                    exercise: _exercises[i],
                    level: _level,
                  ),
                  const SizedBox(height: 13),
                ],
                FitnessCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.tips_and_updates_outlined, color: StrikrColors.accent),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Rest 60–90 seconds between sets. Keep each rep controlled and stop if you feel pain.',
                          style: TextStyle(
                            color: StrikrColors.textSecondary,
                            fontSize: 12,
                            height: 1.45,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _StrengthExercise {
  const _StrengthExercise({
    required this.name,
    required this.icon,
    required this.beginner,
    required this.intermediate,
    required this.advanced,
    required this.storagePath,
  });

  final String name;
  final IconData icon;
  final String beginner;
  final String intermediate;
  final String advanced;
  final String storagePath;

  String prescriptionFor(String level) => switch (level) {
        'Intermediate' => intermediate,
        'Advanced' => advanced,
        _ => beginner,
      };
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.number,
    required this.exercise,
    required this.level,
  });

  final int number;
  final _StrengthExercise exercise;
  final String level;

  @override
  Widget build(BuildContext context) => FitnessCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: StrikrColors.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Text(
                    '$number',
                    style: const TextStyle(
                      color: StrikrColors.accent,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(width: 11),
                Icon(exercise.icon, color: StrikrColors.accent, size: 21),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    exercise.name,
                    style: const TextStyle(
                      color: StrikrColors.textPrimary,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    exercise.prescriptionFor(level),
                    key: Key('strength-prescription-${exercise.name.toLowerCase()}'),
                    style: const TextStyle(
                      color: StrikrColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                FitnessPill(label: level.toUpperCase()),
              ],
            ),
            const SizedBox(height: 13),
            TutorialVideoSection(storagePath: exercise.storagePath),
          ],
        ),
      );
}
