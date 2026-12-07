import 'package:material_ui/material_ui.dart';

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
    setState(() {
      _isRunning = true;
    });

    while (_isRunning && _timeLeft > 0) {
      await Future.delayed(const Duration(seconds: 1));
      if (!_isRunning || !mounted) return; // ✨ Fixed check here
      setState(() {
        _timeLeft--;
      });
    }

    if (_timeLeft == 0 && _currentRound < widget.rounds && _isRunning) {
      _startRest();
    } else if (_timeLeft == 0 && _currentRound >= widget.rounds) {
      setState(() {
        _isRunning = false;
      });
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
      if (!_isResting || !mounted) return; // ✨ Fixed check here
      setState(() {
        _timeLeft--;
      });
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
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('🎉 Workout Complete!'),
        content: const Text('Amazing work! You crushed it! 💪'),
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
    int mins = seconds ~/ 60;
    int secs = seconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: _isResting ? Colors.green : Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Container(
        color: _isResting ? Colors.green[50] : Colors.deepPurple[50],
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _isResting ? '😌 REST' : '🔥 ROUND $_currentRound',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: _isResting ? Colors.green : Colors.deepPurple,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Round $_currentRound of ${widget.rounds}',
              style: const TextStyle(fontSize: 16, color: Colors.black54),
            ),
            const SizedBox(height: 40),
            Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: (_isResting ? Colors.green : Colors.deepPurple)
                        .withValues(alpha: 0.3),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  _formatTime(_timeLeft),
                  style: TextStyle(
                    fontSize: 72,
                    fontWeight: FontWeight.bold,
                    color: _isResting ? Colors.green : Colors.deepPurple,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            ),
            const SizedBox(height: 60),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: _isRunning ? _pauseTimer : _startTimer,
                  icon: Icon(_isRunning ? Icons.pause : Icons.play_arrow),
                  label: Text(_isRunning ? 'Pause' : 'Start'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 16,
                    ),
                    backgroundColor: _isResting
                        ? Colors.green
                        : Colors.deepPurple,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(width: 24),
                OutlinedButton.icon(
                  onPressed: _resetTimer,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reset'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 30,
                      vertical: 16,
                    ),
                    side: const BorderSide(color: Colors.grey),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
