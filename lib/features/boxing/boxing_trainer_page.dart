import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../../theme/strikr_theme.dart';
import '../../widgets/fitness_ui.dart';

class BoxingTrainerPage extends StatefulWidget {
  const BoxingTrainerPage({super.key});

  @override
  State<BoxingTrainerPage> createState() => _BoxingTrainerPageState();
}

class _BoxingTrainerPageState extends State<BoxingTrainerPage> {
  VideoPlayerController? _activeController;
  VideoPlayerController? _nextController;
  bool _isLoading = true;
  String? _errorMessage;
  bool _isTraining = false;
  int _secondsRemaining = 180;
  Timer? _roundTimer;
  int _playbackGeneration = 0;
  String? _selectedCombo;

  static const int _roundDuration = 180;

  final String idlePath = 'assets/boxing_videos/idle.mp4';
  final String jabPath = 'assets/boxing_videos/jab.mp4';
  final String crossPath = 'assets/boxing_videos/cross.mp4';
  final String leftHookPath = 'assets/boxing_videos/lefthook.mp4';
  final String rightHookPath = 'assets/boxing_videos/righthook.mp4';
  final String leftUpperPath = 'assets/boxing_videos/leftupper.mp4';
  final String rightUpperPath = 'assets/boxing_videos/rightupper.mp4';
  final String leftBodyPath = 'assets/boxing_videos/leftbody.mp4';
  final String rightBodyPath = 'assets/boxing_videos/rightbody.mp4';

  final List<Map<String, dynamic>> comboList = [
    {
      'name': 'Jab → Cross',
      'moves': ['jab', 'cross'],
    },
    {
      'name': 'Jab → Left hook',
      'moves': ['jab', 'lefthook'],
    },
    {
      'name': 'Cross → Right hook',
      'moves': ['cross', 'righthook'],
    },
    {
      'name': 'Jab → Cross → Right hook',
      'moves': ['jab', 'cross', 'righthook'],
    },
  ];

  @override
  void initState() {
    super.initState();
    _initPlayers();
  }

  Future<void> _initPlayers() async {
    final active = VideoPlayerController.asset(idlePath);
    final next = VideoPlayerController.asset(idlePath);
    _activeController = active;
    _nextController = next;
    try {
      await Future.wait([active.initialize(), next.initialize()]);
      if (!mounted) return;
      await active.setLooping(true);
      await active.play();
      if (!mounted) return;
      setState(() => _isLoading = false);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = error.toString();
      });
    }
  }

  String _getVideoPath(String moveName) {
    switch (moveName) {
      case 'jab':
        return jabPath;
      case 'cross':
        return crossPath;
      case 'lefthook':
        return leftHookPath;
      case 'righthook':
        return rightHookPath;
      case 'leftupper':
        return leftUpperPath;
      case 'rightupper':
        return rightUpperPath;
      case 'leftbody':
        return leftBodyPath;
      case 'rightbody':
        return rightBodyPath;
      default:
        return idlePath;
    }
  }

  Future<bool> _playNewVideo(
    String videoPath, {
    bool loop = false,
    required int generation,
  }) async {
    final oldNext = _nextController;
    if (oldNext == null || !mounted || generation != _playbackGeneration) {
      return false;
    }
    await oldNext.dispose();
    if (!mounted || generation != _playbackGeneration) return false;

    final incoming = VideoPlayerController.asset(videoPath);
    _nextController = incoming;
    try {
      await incoming.initialize();
      if (!mounted || generation != _playbackGeneration) {
        await incoming.dispose();
        return false;
      }
      await incoming.setLooping(loop);
      final outgoing = _activeController;
      setState(() {
        _activeController = incoming;
        _nextController = outgoing;
      });
      await incoming.play();
      return mounted && generation == _playbackGeneration;
    } catch (error) {
      if (mounted && generation == _playbackGeneration) {
        setState(() => _errorMessage = error.toString());
      }
      return false;
    }
  }

  Future<bool> _waitForVideoEnd(int generation) async {
    final controller = _activeController;
    if (controller == null || !controller.value.isInitialized) return false;
    final completer = Completer<bool>();
    late VoidCallback listener;
    listener = () {
      if (!mounted || generation != _playbackGeneration) {
        controller.removeListener(listener);
        if (!completer.isCompleted) completer.complete(false);
      } else if (controller.value.position >= controller.value.duration) {
        controller.removeListener(listener);
        if (!completer.isCompleted) completer.complete(true);
      }
    };
    controller.addListener(listener);
    return completer.future;
  }

  Future<void> _playSinglePunch(String path) async {
    final generation = ++_playbackGeneration;
    if (!await _playNewVideo(path, generation: generation)) return;
    if (!await _waitForVideoEnd(generation)) return;
    await _playNewVideo(idlePath, loop: true, generation: generation);
  }

  Future<void> _playCombo(List<String> moves, String name) async {
    final generation = ++_playbackGeneration;
    setState(() => _selectedCombo = name);
    for (final move in moves) {
      if (!await _playNewVideo(_getVideoPath(move), generation: generation)) {
        return;
      }
      if (!await _waitForVideoEnd(generation)) return;
    }
    await _playNewVideo(idlePath, loop: true, generation: generation);
    if (mounted && generation == _playbackGeneration) {
      setState(() => _selectedCombo = null);
    }
  }

  void _toggleTraining() {
    if (_isTraining) {
      _stopTraining();
      return;
    }
    setState(() {
      _isTraining = true;
      _secondsRemaining = _roundDuration;
    });
    _roundTimer?.cancel();
    _roundTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsRemaining <= 1) {
        timer.cancel();
        setState(() {
          _secondsRemaining = 0;
          _isTraining = false;
        });
      } else {
        setState(() => _secondsRemaining--);
      }
    });
  }

  void _stopTraining() {
    _roundTimer?.cancel();
    _roundTimer = null;
    if (mounted) setState(() => _isTraining = false);
  }

  String get _formattedTime {
    final minutes = (_secondsRemaining ~/ 60).toString().padLeft(2, '0');
    final seconds = (_secondsRemaining % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  void dispose() {
    _roundTimer?.cancel();
    _playbackGeneration++;
    _activeController?.dispose();
    _nextController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = 1 - (_secondsRemaining / _roundDuration);
    return Scaffold(
      body: SafeArea(
        child: FitnessScreenBackground(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const FitnessPill(label: 'STRIKR  •  BOXING', icon: Icons.bolt),
                const SizedBox(height: 14),
                const Text(
                  'Boxing Trainer',
                  style: TextStyle(
                    color: StrikrColors.textPrimary,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.7,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Sharpen your technique, one punch at a time.',
                  style: TextStyle(
                    color: StrikrColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 20),
                FitnessCard(
                  padding: const EdgeInsets.all(10),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: AspectRatio(
                      aspectRatio: 4 / 3,
                      child: _buildVideoStage(),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                FitnessCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'ROUND 01  /  01',
                              style: TextStyle(
                                color: StrikrColors.textSecondary,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.1,
                              ),
                            ),
                          ),
                          FitnessPill(
                            label: _isTraining ? 'IN SESSION' : '3 MIN ROUND',
                            icon: _isTraining ? Icons.circle : Icons.schedule,
                            color: _isTraining
                                ? StrikrColors.accentSecondary
                                : null,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            _formattedTime,
                            style: const TextStyle(
                              color: StrikrColors.textPrimary,
                              fontSize: 34,
                              height: 1,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${(progress * 100).round()}% complete',
                            style: const TextStyle(
                              color: StrikrColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 13),
                      FitnessProgressBar(value: progress),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                const FitnessSectionHeader(title: 'Build your combinations'),
                const SizedBox(height: 10),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 520 ? 3 : 2;
                    final punches = <(String, String, IconData)>[
                      ('Jab', jabPath, Icons.bolt),
                      ('Cross', crossPath, Icons.flash_on),
                      ('Left Hook', leftHookPath, Icons.rotate_left),
                      ('Right Hook', rightHookPath, Icons.rotate_right),
                      ('Uppercut', leftUpperPath, Icons.north),
                      ('Body', leftBodyPath, Icons.south),
                    ];
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: punches.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        mainAxisExtent: 58,
                      ),
                      itemBuilder: (context, index) {
                        final punch = punches[index];
                        return _PunchButton(
                          label: punch.$1,
                          icon: punch.$3,
                          onPressed: _isLoading
                              ? null
                              : () => _playSinglePunch(punch.$2),
                        );
                      },
                    );
                  },
                ),
                const SizedBox(height: 22),
                FitnessSectionHeader(
                  title: 'Combo drills',
                  actionLabel: '4 drills',
                ),
                const SizedBox(height: 10),
                FitnessCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 4,
                  ),
                  child: Column(
                    children: [
                      for (
                        var index = 0;
                        index < comboList.length;
                        index++
                      ) ...[
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            comboList[index]['name'] as String,
                            style: const TextStyle(
                              color: StrikrColors.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            '${(comboList[index]['moves'] as List<String>).length} punches',
                            style: const TextStyle(
                              color: StrikrColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          trailing: Icon(
                            _selectedCombo == comboList[index]['name']
                                ? Icons.equalizer
                                : Icons.play_circle_outline,
                            color: StrikrColors.accent,
                          ),
                          onTap: _isLoading
                              ? null
                              : () => _playCombo(
                                  List<String>.from(
                                    comboList[index]['moves'] as List,
                                  ),
                                  comboList[index]['name'] as String,
                                ),
                        ),
                        if (index < comboList.length - 1)
                          const Divider(height: 1, color: StrikrColors.border),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _toggleTraining,
                    icon: Icon(
                      _isTraining
                          ? Icons.stop_circle_outlined
                          : Icons.play_arrow_rounded,
                    ),
                    label: Text(
                      _isTraining ? 'Stop training' : 'Start training',
                    ),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(58),
                      backgroundColor: _isTraining
                          ? StrikrColors.surfaceRaised
                          : StrikrColors.accent,
                      foregroundColor: _isTraining
                          ? StrikrColors.textPrimary
                          : StrikrColors.backgroundDeep,
                      side: _isTraining
                          ? const BorderSide(color: StrikrColors.border)
                          : BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Center(
                  child: Text(
                    'One focused 3-minute round',
                    style: TextStyle(
                      color: StrikrColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVideoStage() {
    if (_isLoading) {
      return const ColoredBox(
        color: StrikrColors.backgroundDeep,
        child: Center(
          child: CircularProgressIndicator(color: StrikrColors.accent),
        ),
      );
    }
    if (_errorMessage != null) {
      return ColoredBox(
        color: StrikrColors.backgroundDeep,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Text(
              'Unable to load the boxing video.\n$_errorMessage',
              textAlign: TextAlign.center,
              style: const TextStyle(color: StrikrColors.textSecondary),
            ),
          ),
        ),
      );
    }
    final controller = _activeController;
    if (controller == null || !controller.value.isInitialized) {
      return const ColoredBox(color: StrikrColors.backgroundDeep);
    }
    return ColoredBox(
      color: StrikrColors.backgroundDeep,
      child: Center(
        child: FittedBox(
          fit: BoxFit.contain,
          child: SizedBox(
            width: controller.value.size.width,
            height: controller.value.size.height,
            child: VideoPlayer(controller),
          ),
        ),
      ),
    );
  }
}

class _PunchButton extends StatelessWidget {
  const _PunchButton({required this.label, required this.icon, this.onPressed});

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 17),
      label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      style: OutlinedButton.styleFrom(
        foregroundColor: StrikrColors.textPrimary,
        backgroundColor: StrikrColors.surface,
        side: const BorderSide(color: StrikrColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      ),
    );
  }
}
