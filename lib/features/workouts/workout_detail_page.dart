import 'package:material_ui/material_ui.dart';

import '../../theme/strikr_theme.dart';
import '../../widgets/fitness_ui.dart';

class WorkoutDetailPage extends StatefulWidget {
  final String title;
  final int rounds;
  final int roundMinutes;
  final int restSeconds;

  const WorkoutDetailPage({
    super.key,
    required this.title,
    required this.rounds,
    required this.roundMinutes,
    required this.restSeconds,
  });

  @override
  State<WorkoutDetailPage> createState() => _WorkoutDetailPageState();
}

class _WorkoutDetailPageState extends State<WorkoutDetailPage> {
  int _currentRound = 1;
  int _timeLeft = 0;
  bool _isRunning = false;
  bool _isResting = false;

  @override
  void initState() {
    super.initState();
    _timeLeft = widget.roundMinutes * 60;
  }

  Future<void> _startTimer() async {
    setState(() => _isRunning = true);

    while (_isRunning && _timeLeft > 0) {
      await Future.delayed(const Duration(seconds: 1));
      if (!_isRunning || !mounted) return;
      setState(() => _timeLeft--);
    }

    if (_timeLeft == 0 && _currentRound < widget.rounds && _isRunning) {
      _startRest();
    } else if (_timeLeft == 0 && _currentRound >= widget.rounds) {
      setState(() => _isRunning = false);
      _showCompleteMessage();
    }
  }

  Future<void> _startRest() async {
    setState(() {
      _isResting = true;
      _timeLeft = widget.restSeconds;
    });

    while (_isResting && _timeLeft > 0) {
      await Future.delayed(const Duration(seconds: 1));
      if (!_isResting || !mounted) return;
      setState(() => _timeLeft--);
    }

    if (_timeLeft == 0 && _isResting) {
      setState(() {
        _isResting = false;
        _currentRound++;
        _timeLeft = widget.roundMinutes * 60;
      });
      _startTimer();
    }
  }

  void _pauseTimer() {
    setState(() {
      _isRunning = false;
      _isResting = false;
    });
  }

  void _resetTimer() {
    setState(() {
      _isRunning = false;
      _isResting = false;
      _currentRound = 1;
      _timeLeft = widget.roundMinutes * 60;
    });
  }

  void _showCompleteMessage() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Workout complete'),
        content: const Text('Strong work. You finished every round.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final totalSeconds = _isResting
        ? widget.restSeconds
        : widget.roundMinutes * 60;
    final progress = totalSeconds == 0
        ? 0.0
        : (1 - (_timeLeft / totalSeconds)).clamp(0.0, 1.0).toDouble();
    final accent = _isResting
        ? StrikrColors.accentSecondary
        : StrikrColors.accent;

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: FitnessScreenBackground(
        child: SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 26, 22, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    FitnessPill(
                      label: _isResting ? 'RECOVER' : 'ROUND $_currentRound',
                      icon: _isResting ? Icons.self_improvement : Icons.bolt,
                      color: accent,
                    ),
                    const SizedBox(height: 15),
                    Text(
                      _isResting ? 'Catch your breath.' : 'Stay sharp.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: StrikrColors.textPrimary,
                        fontSize: 27,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Round $_currentRound of ${widget.rounds}  ·  ${widget.roundMinutes} min rounds',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: StrikrColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 24),
                    FitnessCard(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        children: [
                          SizedBox(
                            height: 218,
                            width: 218,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                SizedBox.expand(
                                  child: CircularProgressIndicator(
                                    value: progress,
                                    strokeWidth: 10,
                                    strokeCap: StrokeCap.round,
                                    backgroundColor: StrikrColors.border,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      accent,
                                    ),
                                  ),
                                ),
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      _formatTime(_timeLeft),
                                      style: TextStyle(
                                        color: StrikrColors.textPrimary,
                                        fontSize: 53,
                                        height: 1,
                                        fontWeight: FontWeight.w800,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      _isResting ? 'REST' : 'TIME LEFT',
                                      style: const TextStyle(
                                        color: StrikrColors.textSecondary,
                                        fontSize: 10,
                                        letterSpacing: 1.4,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 23),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Round $_currentRound / ${widget.rounds}',
                                  style: const TextStyle(
                                    color: StrikrColors.textPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Text(
                                '${(progress * 100).round()}% complete',
                                style: const TextStyle(
                                  color: StrikrColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          FitnessProgressBar(
                            value: progress,
                            startColor: accent,
                            endColor: StrikrColors.accentSecondary,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        FilledButton.icon(
                          onPressed: _isRunning ? _pauseTimer : _startTimer,
                          icon: Icon(
                            _isRunning
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                          ),
                          label: Text(_isRunning ? 'Pause' : 'Start round'),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 17,
                            ),
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: _resetTimer,
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Reset'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: StrikrColors.textPrimary,
                            side: const BorderSide(color: StrikrColors.border),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 22,
                              vertical: 17,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      _isResting
                          ? 'Rest for ${widget.restSeconds} seconds before the next round.'
                          : 'Keep your guard up and focus on clean technique.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: StrikrColors.textSecondary,
                        fontSize: 12,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
