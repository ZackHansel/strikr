import 'package:material_ui/material_ui.dart';

import '../../theme/strikr_theme.dart';
import '../../widgets/fitness_ui.dart';

class GymLogPage extends StatefulWidget {
  final VoidCallback onStartWorkout;
  final ValueChanged<int>? onActivityCountChanged;

  const GymLogPage({
    super.key,
    required this.onStartWorkout,
    this.onActivityCountChanged,
  });

  @override
  State<GymLogPage> createState() => _GymLogPageState();
}

class _GymLogPageState extends State<GymLogPage> {
  static const int _weeklyGoal = 5;
  final List<_ActivityEntry> _entries = [];

  int get _thisWeekCount {
    final now = DateTime.now();
    final monday = DateTime(now.year, now.month, now.day - (now.weekday - 1));
    final nextMonday = monday.add(const Duration(days: 7));
    return _entries
        .where(
          (entry) =>
              !entry.performedAt.isBefore(monday) &&
              entry.performedAt.isBefore(nextMonday),
        )
        .map(
          (entry) => DateTime(
            entry.performedAt.year,
            entry.performedAt.month,
            entry.performedAt.day,
          ),
        )
        .toSet()
        .length;
  }

  Future<void> _addActivity() async {
    final entry = await showDialog<_ActivityEntry>(
      context: context,
      builder: (_) => const _AddActivityDialog(),
    );
    if (!mounted || entry == null) return;
    setState(() => _entries.insert(0, entry));
    widget.onActivityCountChanged?.call(_thisWeekCount);
  }

  String _dateLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);
    final time = TimeOfDay.fromDateTime(date).format(context);
    if (day == today) return 'Today · $time';
    final yesterday = today.subtract(const Duration(days: 1));
    if (day == yesterday) return 'Yesterday · $time';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day} · $time';
  }

  @override
  Widget build(BuildContext context) {
    final count = _thisWeekCount;
    final remaining = (_weeklyGoal - count).clamp(0, _weeklyGoal);
    return Scaffold(
      backgroundColor: StrikrColors.background,
      appBar: AppBar(
        title: const Text('Gym Log'),
        actions: [
          IconButton(
            tooltip: 'Add activity',
            onPressed: _addActivity,
            icon: const Icon(
              Icons.add_circle_outline,
              color: StrikrColors.accent,
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: FitnessScreenBackground(
        child: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              const Text(
                'BUILD YOUR MOMENTUM',
                style: TextStyle(
                  color: StrikrColors.accent,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.6,
                ),
              ),
              const SizedBox(height: 7),
              const Text(
                'Every session counts.',
                style: TextStyle(
                  color: StrikrColors.textPrimary,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 20),
              FitnessCard(
                color: StrikrColors.surfaceRaised,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'WEEKLY ACTIVITY GOAL',
                            style: TextStyle(
                              color: StrikrColors.textSecondary,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.1,
                            ),
                          ),
                        ),
                        FitnessPill(
                          label: 'THIS WEEK',
                          icon: Icons.calendar_today,
                          color: StrikrColors.accentSecondary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '$count',
                          style: const TextStyle(
                            color: StrikrColors.textPrimary,
                            fontSize: 38,
                            height: 1,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.only(left: 6, bottom: 4),
                          child: Text(
                            '/ 5 sessions',
                            style: TextStyle(
                              color: StrikrColors.textSecondary,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${(count / _weeklyGoal * 100).round()}%',
                          style: const TextStyle(
                            color: StrikrColors.accent,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Semantics(
                      label:
                          '$count of $_weeklyGoal sessions completed this week',
                      child: FitnessProgressBar(
                        value: count / _weeklyGoal,
                        height: 10,
                      ),
                    ),
                    const SizedBox(height: 11),
                    Text(
                      count == 0
                          ? 'Log your first session to get started.'
                          : remaining == 0
                          ? 'Weekly goal reached. Strong work.'
                          : '$remaining more ${remaining == 1 ? 'session' : 'sessions'} to reach your goal',
                      style: const TextStyle(
                        color: StrikrColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 27),
              FitnessSectionHeader(
                title: 'Activity',
                actionLabel: '＋ Add activity',
                onAction: _addActivity,
              ),
              const SizedBox(height: 10),
              if (_entries.isEmpty)
                FitnessCard(
                  padding: const EdgeInsets.fromLTRB(20, 27, 20, 25),
                  child: Column(
                    children: [
                      Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          color: StrikrColors.accent.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(
                          Icons.fitness_center,
                          color: StrikrColors.accent,
                          size: 27,
                        ),
                      ),
                      const SizedBox(height: 15),
                      const Text(
                        'Your log starts here',
                        style: TextStyle(
                          color: StrikrColors.textPrimary,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 7),
                      const Text(
                        'No activity logged yet. Add an exercise to capture your sets and reps, or start a workout when you’re ready.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: StrikrColors.textSecondary,
                          height: 1.5,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 17),
                      OutlinedButton.icon(
                        onPressed: _addActivity,
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Add your first activity'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: StrikrColors.accent,
                          side: const BorderSide(color: StrikrColors.accent),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                ..._entries.asMap().entries.map((item) {
                  final index = item.key;
                  final entry = item.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: FitnessCard(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: StrikrColors.accent.withValues(
                                alpha: 0.12,
                              ),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.fitness_center,
                              color: StrikrColors.accent,
                              size: 21,
                            ),
                          ),
                          const SizedBox(width: 13),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  entry.name,
                                  style: const TextStyle(
                                    color: StrikrColors.textPrimary,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  '${entry.sets} sets  ·  ${entry.reps} reps',
                                  style: const TextStyle(
                                    color: StrikrColors.textSecondary,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 9),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.schedule,
                                      size: 13,
                                      color: StrikrColors.textSecondary,
                                    ),
                                    const SizedBox(width: 5),
                                    Expanded(
                                      child: Text(
                                        'Last performed · ${_dateLabel(entry.performedAt)}',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: StrikrColors.textSecondary,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Remove ${entry.name}',
                            onPressed: () {
                              setState(() => _entries.removeAt(index));
                              widget.onActivityCountChanged?.call(
                                _thisWeekCount,
                              );
                            },
                            icon: const Icon(Icons.close, size: 19),
                            color: StrikrColors.textSecondary,
                            visualDensity: VisualDensity.compact,
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          decoration: const BoxDecoration(
            color: StrikrColors.backgroundDeep,
            border: Border(top: BorderSide(color: StrikrColors.border)),
          ),
          child: FilledButton.icon(
            onPressed: widget.onStartWorkout,
            icon: const Icon(Icons.play_arrow_rounded, size: 23),
            label: const Text('Start Workout'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
            ),
          ),
        ),
      ),
    );
  }
}

class _ActivityEntry {
  final String name;
  final int sets;
  final int reps;
  final DateTime performedAt;

  const _ActivityEntry({
    required this.name,
    required this.sets,
    required this.reps,
    required this.performedAt,
  });
}

class _AddActivityDialog extends StatefulWidget {
  const _AddActivityDialog();

  @override
  State<_AddActivityDialog> createState() => _AddActivityDialogState();
}

class _AddActivityDialogState extends State<_AddActivityDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _setsController = TextEditingController(text: '3');
  final _repsController = TextEditingController(text: '10');

  @override
  void dispose() {
    _nameController.dispose();
    _setsController.dispose();
    _repsController.dispose();
    super.dispose();
  }

  String? _positiveNumber(String? value) {
    final number = int.tryParse(value?.trim() ?? '');
    return number == null || number < 1
        ? 'Enter a number greater than zero'
        : null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      _ActivityEntry(
        name: _nameController.text.trim(),
        sets: int.parse(_setsController.text.trim()),
        reps: int.parse(_repsController.text.trim()),
        performedAt: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: StrikrColors.surface,
      title: const Text(
        'Add activity',
        style: TextStyle(
          color: StrikrColors.textPrimary,
          fontWeight: FontWeight.w800,
        ),
      ),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Exercise name',
                  hintText: 'e.g. Goblet squat',
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter an exercise name'
                    : null,
              ),
              const SizedBox(height: 13),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _setsController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Sets'),
                      validator: _positiveNumber,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _repsController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Reps'),
                      validator: _positiveNumber,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save activity')),
      ],
    );
  }
}
