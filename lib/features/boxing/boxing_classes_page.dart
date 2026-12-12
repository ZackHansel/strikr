import 'package:material_ui/material_ui.dart';

import '../../theme/strikr_theme.dart';
import '../../widgets/fitness_ui.dart';
import '../tutorials/tutorial_video_section.dart';

class BoxingClassesPage extends StatelessWidget {
  const BoxingClassesPage({super.key});

  static const _classes = <_BoxingClass>[
    _BoxingClass(
      title: 'Attack',
      subtitle: 'Build sharp, confident offense.',
      icon: Icons.sports_mma_rounded,
      storagePath: 'tutorial_videos/boxing/attack',
    ),
    _BoxingClass(
      title: 'Defense',
      subtitle: 'Practice guard, slips, and counters.',
      icon: Icons.shield_outlined,
      storagePath: 'tutorial_videos/boxing/defense',
    ),
    _BoxingClass(
      title: 'Footwork',
      subtitle: 'Move with balance and control.',
      icon: Icons.directions_run_rounded,
      storagePath: 'tutorial_videos/boxing/footwork',
    ),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: StrikrColors.background,
        appBar: AppBar(title: const Text('Boxing Classes')),
        body: FitnessScreenBackground(
          child: SafeArea(
            top: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: [
                const Text(
                  'LEARN THE FUNDAMENTALS',
                  style: TextStyle(
                    color: StrikrColors.accent,
                    fontSize: 11,
                    letterSpacing: 1.6,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Train every part of your game.',
                  style: TextStyle(
                    color: StrikrColors.textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'Choose a class and follow the tutorials at your own pace.',
                  style: TextStyle(
                    color: StrikrColors.textSecondary,
                    fontSize: 13,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 20),
                for (final boxingClass in _classes) ...[
                  _BoxingClassCard(boxingClass: boxingClass),
                  const SizedBox(height: 13),
                ],
              ],
            ),
          ),
        ),
      );
}

class _BoxingClass {
  const _BoxingClass({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.storagePath,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String storagePath;
}

class _BoxingClassCard extends StatelessWidget {
  const _BoxingClassCard({required this.boxingClass});

  final _BoxingClass boxingClass;

  @override
  Widget build(BuildContext context) => FitnessCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: StrikrColors.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(boxingClass.icon, color: StrikrColors.accent),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        boxingClass.title,
                        style: const TextStyle(
                          color: StrikrColors.textPrimary,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        boxingClass.subtitle,
                        style: const TextStyle(
                          color: StrikrColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 13),
            TutorialVideoSection(storagePath: boxingClass.storagePath),
          ],
        ),
      );
}
