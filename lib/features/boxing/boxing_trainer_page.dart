import 'dart:async';
import 'dart:math';

import 'package:firebase_storage/firebase_storage.dart';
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
  String? _startupError;
  String? _videoNotice;
  bool _isTraining = false;
  bool _isPaused = false;
  bool _trainingCompleted = false;
  int _secondsRemaining = 180;
  Timer? _roundTimer;
  int _playbackGeneration = 0;
  int _trainingGeneration = 0;
  int? _lastRandomComboIndex;
  final Random _random = Random();
  String? _selectedCombo;
  final Map<String, Future<String?>> _storageUrlCache = {};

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

  // Optional Firebase Storage objects; each falls back to its matching asset.
  static const Map<String, String> _storageVideoPaths = {
    'jab': 'boxing_videos/jab.mp4',
    'cross': 'boxing_videos/cross.mp4',
    'lefthook': 'boxing_videos/lefthook.mp4',
    'righthook': 'boxing_videos/righthook.mp4',
    'leftupper': 'boxing_videos/leftupper.mp4',
    'rightupper': 'boxing_videos/rightupper.mp4',
    'leftbody': 'boxing_videos/leftbody.mp4',
    'rightbody': 'boxing_videos/rightbody.mp4',
  };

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
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _startupError = 'The preview video could not be loaded.';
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
    bool isNetworkUrl = false,
    required int generation,
  }) async {
    final oldNext = _nextController;
    if (!mounted || generation != _playbackGeneration) {
      return false;
    }
    if (oldNext != null && !identical(oldNext, _activeController)) {
      await _disposeController(oldNext);
    }
    if (!mounted || generation != _playbackGeneration) return false;

    _nextController = null;
    final incoming = isNetworkUrl
        ? VideoPlayerController.networkUrl(Uri.parse(videoPath))
        : VideoPlayerController.asset(videoPath);
    _nextController = incoming;
    try {
      await incoming.initialize();
      if (!mounted || generation != _playbackGeneration) {
        await _disposeController(incoming);
        return false;
      }
      await incoming.setLooping(loop);
      await incoming.play();
      if (!mounted || generation != _playbackGeneration) {
        await _disposeController(incoming);
        return false;
      }
      final outgoing = _activeController;
      setState(() {
        _activeController = incoming;
        _nextController = outgoing;
        _videoNotice = null;
      });
      return mounted && generation == _playbackGeneration;
    } catch (_) {
      await _disposeController(incoming);
      if (mounted && generation == _playbackGeneration) {
        if (identical(_nextController, incoming)) _nextController = null;
        setState(() => _videoNotice = 'That video source is unavailable.');
        await _restoreSpareController(generation);
      }
      return false;
    }
  }

  Future<void> _restoreSpareController(int generation) async {
    if (!mounted || generation != _playbackGeneration || _nextController != null) {
      return;
    }
    final spare = VideoPlayerController.asset(idlePath);
    try {
      await spare.initialize();
      if (!mounted || generation != _playbackGeneration) {
        await _disposeController(spare);
        return;
      }
      await spare.setLooping(true);
      _nextController = spare;
    } catch (_) {
      await _disposeController(spare);
    }
  }

  Future<void> _disposeController(VideoPlayerController controller) async {
    try {
      await controller.dispose();
    } catch (_) {
      // A failed or unregistered platform player must not crash the trainer.
    }
  }

  Future<String?> _getStorageUrl(String moveName) {
    final storagePath = _storageVideoPaths[moveName];
    if (storagePath == null) return Future.value(null);
    return _storageUrlCache.putIfAbsent(moveName, () async {
      try {
        return await FirebaseStorage.instance.ref(storagePath).getDownloadURL();
      } catch (_) {
        // Keep the bundled clip available when Firebase Storage is offline,
        // unconfigured, or does not contain this optional object.
        return null;
      }
    });
  }

  Future<bool> _playMove(String moveName, int generation) async {
    final storageUrl = await _getStorageUrl(moveName);
    if (!mounted || generation != _playbackGeneration) return false;
    if (storageUrl != null) {
      final started = await _playNewVideo(
        storageUrl,
        isNetworkUrl: true,
        generation: generation,
      );
      if (started &&
          await _waitForVideoEnd(
            generation,
            timeout: const Duration(seconds: 5),
          )) {
        return true;
      }
    }
    if (!mounted || generation != _playbackGeneration) return false;

    final started = await _playNewVideo(
      _getVideoPath(moveName),
      generation: generation,
    );
    if (started &&
        await _waitForVideoEnd(
          generation,
          timeout: const Duration(seconds: 5),
        )) {
      return true;
    }
    if (!mounted || generation != _playbackGeneration) return false;
    if (mounted) {
      setState(() => _videoNotice = 'The ${_moveLabel(moveName)} clip is unavailable.');
    }
    return false;
  }

  String _moveLabel(String moveName) {
    return switch (moveName) {
      'jab' => 'Jab',
      'cross' => 'Cross',
      'lefthook' => 'Left Hook',
      'righthook' => 'Right Hook',
      'leftupper' => 'Left Upper',
      'rightupper' => 'Right Upper',
      'leftbody' => 'Left Body',
      'rightbody' => 'Right Body',
      _ => 'boxing move',
    };
  }

  Future<bool> _waitForVideoEnd(
    int generation, {
    Duration timeout = const Duration(seconds: 5),
  }) async {
    final controller = _activeController;
    if (controller == null || !controller.value.isInitialized) return false;
    if (controller.value.hasError) return false;
    final completer = Completer<bool>();
    late VoidCallback listener;
    listener = () {
      if (!mounted || generation != _playbackGeneration) {
        controller.removeListener(listener);
        if (!completer.isCompleted) completer.complete(false);
      } else if (controller.value.hasError) {
        controller.removeListener(listener);
        if (!completer.isCompleted) completer.complete(false);
      } else if (controller.value.position >= controller.value.duration) {
        controller.removeListener(listener);
        if (!completer.isCompleted) completer.complete(true);
      }
    };
    controller.addListener(listener);
    return completer.future.timeout(
      timeout,
      onTimeout: () {
        controller.removeListener(listener);
        return false;
      },
    );
  }

  Future<void> _playSinglePunch(String moveName) async {
    final generation = ++_playbackGeneration;
    if (!await _playMove(moveName, generation)) {
      if (mounted && generation == _playbackGeneration) {
        await _playNewVideo(idlePath, loop: true, generation: generation);
      }
      return;
    }
    await _playNewVideo(idlePath, loop: true, generation: generation);
  }

  Future<bool> _playCombo(List<String> moves, String name) async {
    final generation = ++_playbackGeneration;
    setState(() => _selectedCombo = name);
    for (final move in moves) {
      if (generation != _playbackGeneration) return false;
      if (!await _playMove(move, generation)) continue;
    }
    if (!await _playNewVideo(idlePath, loop: true, generation: generation)) {
      return false;
    }
    if (mounted && generation == _playbackGeneration) {
      setState(() => _selectedCombo = null);
    }
    return true;
  }

  void _toggleTraining() {
    if (_isTraining) {
      _pauseTraining();
      return;
    }
    if (_isPaused) {
      _resumeTraining();
      return;
    }
    _startTraining();
  }

  void _startTraining() {
    final session = ++_trainingGeneration;
    _playbackGeneration++;
    _roundTimer?.cancel();
    setState(() {
      _isTraining = true;
      _isPaused = false;
      _trainingCompleted = false;
      _secondsRemaining = _roundDuration;
      _selectedCombo = null;
    });
    _startRoundTimer();
    unawaited(_runRandomComboLoop(session));
  }

  void _startRoundTimer() {
    _roundTimer?.cancel();
    _roundTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (!_isTraining) return;
      if (_secondsRemaining <= 1) {
        timer.cancel();
        _roundTimer = null;
        _trainingGeneration++;
        final generation = ++_playbackGeneration;
        _activeController?.pause();
        setState(() {
          _secondsRemaining = 0;
          _isTraining = false;
          _isPaused = false;
          _trainingCompleted = true;
          _selectedCombo = null;
        });
        unawaited(
          _playNewVideo(idlePath, loop: true, generation: generation),
        );
      } else {
        setState(() => _secondsRemaining--);
      }
    });
  }

  void _pauseTraining() {
    _roundTimer?.cancel();
    _roundTimer = null;
    _trainingGeneration++;
    _playbackGeneration++;
    _activeController?.pause();
    setState(() {
      _isTraining = false;
      _isPaused = true;
    });
  }

  void _resumeTraining() {
    final session = ++_trainingGeneration;
    _playbackGeneration++;
    setState(() {
      _isTraining = true;
      _isPaused = false;
      _trainingCompleted = false;
    });
    _startRoundTimer();
    unawaited(_runRandomComboLoop(session));
  }

  Future<void> _runRandomComboLoop(int session) async {
    while (mounted && _isTraining && session == _trainingGeneration) {
      final nextIndex = _random.nextInt(comboList.length);
      final selectedIndex =
          comboList.length > 1 && nextIndex == _lastRandomComboIndex
          ? (nextIndex + 1 + _random.nextInt(comboList.length - 1)) %
                comboList.length
          : nextIndex;
      _lastRandomComboIndex = selectedIndex;
      final combo = comboList[selectedIndex];
      final completed = await _playCombo(
        List<String>.from(combo['moves'] as List),
        combo['name'] as String,
      );
      if (!completed) {
        if (!mounted || !_isTraining || session != _trainingGeneration) return;
        await Future<void>.delayed(const Duration(milliseconds: 500));
      }
    }
  }

  void _endTraining() {
    _roundTimer?.cancel();
    _roundTimer = null;
    _trainingGeneration++;
    final generation = ++_playbackGeneration;
    _activeController?.pause();
    if (mounted) {
      setState(() {
        _isTraining = false;
        _isPaused = false;
        _trainingCompleted = false;
        _selectedCombo = null;
      });
    }
    unawaited(_playNewVideo(idlePath, loop: true, generation: generation));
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
    final active = _activeController;
    final next = _nextController;
    if (active != null) unawaited(_disposeController(active));
    if (next != null && !identical(next, active)) {
      unawaited(_disposeController(next));
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FitnessScreenBackground(
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (_isTraining) {
                return constraints.maxWidth >= 900
                    ? _buildWideActiveTrainer()
                    : _buildCompactActiveTrainer(
                        constraints.maxHeight,
                        constraints.maxWidth,
                      );
              }
              return constraints.maxWidth >= 900
                  ? _buildWideTrainer()
                  : _buildCompactTrainer();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildVideoCard({double aspectRatio = 3 / 4}) {
    return FitnessCard(
      key: const Key('boxing-video-stage'),
      padding: const EdgeInsets.all(9),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: AspectRatio(aspectRatio: aspectRatio, child: _buildVideoStage()),
      ),
    );
  }

  Widget _buildRoundCard({bool compact = false, bool dense = false}) {
    final progress = 1 - (_secondsRemaining / _roundDuration);
    final status = _isTraining
        ? 'IN SESSION'
        : _isPaused
        ? 'PAUSED'
        : _trainingCompleted
        ? 'COMPLETED'
        : '3 MIN ROUND';
    return FitnessCard(
      padding: EdgeInsets.all(dense ? 8 : compact ? 12 : 16),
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
                label: status,
                icon: _isTraining
                    ? Icons.circle
                    : _isPaused
                    ? Icons.pause_circle_outline
                    : _trainingCompleted
                    ? Icons.check_circle_outline
                    : Icons.schedule,
                color: _isTraining || _isPaused || _trainingCompleted
                    ? StrikrColors.accentSecondary
                    : null,
              ),
            ],
          ),
          SizedBox(height: dense ? 4 : compact ? 6 : 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _formattedTime,
                style: TextStyle(
                  color: StrikrColors.textPrimary,
                  fontSize: dense ? 26 : compact ? 30 : 34,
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
          SizedBox(height: dense ? 5 : compact ? 8 : 12),
          FitnessProgressBar(
            value: progress,
            height: dense ? 5 : compact ? 7 : 9,
          ),
          SizedBox(height: dense ? 5 : compact ? 8 : 12),
          Text(
            _videoNotice != null
                ? 'VIDEO CLIP UNAVAILABLE  ·  $_videoNotice'
                : _trainingCompleted
                ? 'Training complete. Excellent work.'
                : _isTraining
                ? '3-minute round in progress'
                : _selectedCombo != null
                ? 'NOW PLAYING  ·  $_selectedCombo'
                : _isPaused
                ? 'PAUSED  ·  Ready to resume'
                : 'CURRENT COMBO  ·  Ready when you are',
            key: const Key('boxing-current-combo'),
            style: TextStyle(
              color: _trainingCompleted || _isTraining || _videoNotice != null
                  ? StrikrColors.accent
                  : StrikrColors.textSecondary,
              fontSize: dense
                  ? 10
                  : compact
                  ? 11
                  : 12,
              height: 1.2,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPunchColumn(
    String heading,
    List<(String, String, IconData)> punches,
    {bool compact = false},
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          heading,
          style: const TextStyle(
            color: StrikrColors.textSecondary,
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
        SizedBox(height: compact ? 5 : 10),
        for (var index = 0; index < punches.length; index++) ...[
          SizedBox(
            width: double.infinity,
            height: compact ? 48 : 58,
            child: _PunchButton(
              label: punches[index].$1,
              icon: punches[index].$3,
              compact: compact,
              onPressed: _controlsEnabled
                  ? () => _playSinglePunch(punches[index].$2)
                  : null,
            ),
          ),
          if (index < punches.length - 1)
            SizedBox(height: compact ? 4 : 9),
        ],
      ],
    );
  }

  bool get _controlsEnabled =>
      !_isLoading && !_isTraining;

  Widget _buildComboSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FitnessSectionHeader(
          title: 'Combo drills',
          actionLabel: '${comboList.length} drills',
        ),
        const SizedBox(height: 10),
        FitnessCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Column(
            children: [
              for (var index = 0; index < comboList.length; index++) ...[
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
                  onTap: _controlsEnabled
                      ? () {
                          _playCombo(
                            List<String>.from(
                              comboList[index]['moves'] as List,
                            ),
                            comboList[index]['name'] as String,
                          );
                        }
                      : null,
                ),
                if (index < comboList.length - 1)
                  const Divider(height: 1, color: StrikrColors.border),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTrainingButton() {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: _isLoading ? null : _toggleTraining,
        icon: Icon(
          Icons.play_arrow_rounded,
        ),
        label: Text(_isPaused ? 'Resume training' : 'Start training'),
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(58),
          backgroundColor: StrikrColors.accent,
          foregroundColor: StrikrColors.backgroundDeep,
        ),
      ),
    );
  }

  Widget _buildActiveComboCard({bool dense = false}) {
    return FitnessCard(
      key: const Key('boxing-active-combo'),
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 10 : 14,
        vertical: dense ? 9 : 12,
      ),
      child: Row(
        children: [
          Icon(
            Icons.equalizer_rounded,
            color: StrikrColors.accent,
            size: dense ? 20 : 24,
          ),
          SizedBox(width: dense ? 9 : 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _selectedCombo == null ? 'NEXT UP' : 'NOW PLAYING',
                  style: const TextStyle(
                    color: StrikrColors.textSecondary,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _selectedCombo ?? 'Choosing a random combo…',
                  key: const Key('boxing-active-combo-name'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: StrikrColors.textPrimary,
                    fontSize: dense ? 12 : 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveActions({bool dense = false}) {
    return Row(
      children: [
        Expanded(
          child: FilledButton.icon(
            key: const Key('boxing-pause-training'),
            onPressed: _pauseTraining,
            icon: const Icon(Icons.pause_rounded),
            label: const Text('Pause'),
            style: FilledButton.styleFrom(
              minimumSize: Size.fromHeight(dense ? 40 : 48),
              backgroundColor: StrikrColors.accent,
              foregroundColor: StrikrColors.backgroundDeep,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedButton.icon(
            key: const Key('boxing-end-training'),
            onPressed: _endTraining,
            icon: const Icon(Icons.stop_rounded),
            label: const Text('End training'),
            style: OutlinedButton.styleFrom(
              minimumSize: Size.fromHeight(dense ? 40 : 48),
              foregroundColor: StrikrColors.textPrimary,
              side: const BorderSide(color: StrikrColors.border),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCompactActiveTrainer(double maxHeight, double maxWidth) {
    final dense = maxHeight < 560;
    final videoHeightFactor = maxHeight < 600 ? 0.29 : 0.38;
    final videoHeight = (maxHeight * videoHeightFactor)
        .clamp(120.0, maxHeight * 0.42)
        .toDouble();
    final stageContentWidth = (maxWidth - 50).clamp(100.0, 1200.0).toDouble();
    final stageContentHeight =
        (videoHeight - (dense ? 4 : 8) - 18).clamp(50.0, 1200.0).toDouble();
    final videoAspectRatio =
        (stageContentWidth / stageContentHeight).clamp(0.6, 1.4).toDouble();
    return SingleChildScrollView(
      key: const Key('boxing-active-page-scroll'),
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: [
          SizedBox(
            height: videoHeight,
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, dense ? 4 : 8, 16, 0),
              child: Center(
                child: _buildVideoCard(aspectRatio: videoAspectRatio),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              dense ? 5 : 8,
              16,
              dense ? 6 : 10,
            ),
            child: Column(
              children: [
                _buildRoundCard(compact: true, dense: dense),
                SizedBox(height: dense ? 5 : 8),
                _buildActiveComboCard(dense: dense),
                SizedBox(height: dense ? 8 : 14),
                _buildActiveActions(dense: dense),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWideActiveTrainer() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Center(child: _buildVideoCard()),
          ),
          const SizedBox(width: 18),
          Expanded(
            flex: 2,
            child: Column(
              children: [
                _buildRoundCard(compact: true),
                const SizedBox(height: 10),
                _buildActiveComboCard(),
                const Spacer(),
                _buildActiveActions(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactTrainer() {
    const leftPunches = <(String, String, IconData)>[
      ('Jab', 'jab', Icons.bolt),
      ('Left Hook', 'lefthook', Icons.rotate_left),
      ('Left Upper', 'leftupper', Icons.north),
      ('Left Body', 'leftbody', Icons.south),
    ];
    const rightPunches = <(String, String, IconData)>[
      ('Cross', 'cross', Icons.flash_on),
      ('Right Hook', 'righthook', Icons.rotate_right),
      ('Right Upper', 'rightupper', Icons.north),
      ('Right Body', 'rightbody', Icons.south),
    ];
    return SingleChildScrollView(
      key: const Key('boxing-page-scroll'),
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      flex: 2,
                      child: _buildPunchColumn(
                        'LEFT',
                        leftPunches,
                        compact: true,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(flex: 5, child: _buildVideoCard()),
                    const SizedBox(width: 6),
                    Expanded(
                      flex: 2,
                      child: _buildPunchColumn(
                        'RIGHT',
                        rightPunches,
                        compact: true,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Column(
              children: [
                const SizedBox(height: 16),
                _buildRoundCard(),
                const SizedBox(height: 20),
                _buildComboSection(),
                const SizedBox(height: 18),
                _buildTrainingButton(),
                const SizedBox(height: 8),
                const Text(
                  'One focused 3-minute round',
                  style: TextStyle(
                    color: StrikrColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWideTrainer() {
    const leftPunches = <(String, String, IconData)>[
      ('Jab', 'jab', Icons.bolt),
      ('Left Hook', 'lefthook', Icons.rotate_left),
      ('Left Upper', 'leftupper', Icons.north),
      ('Left Body', 'leftbody', Icons.south),
    ];
    const rightPunches = <(String, String, IconData)>[
      ('Cross', 'cross', Icons.flash_on),
      ('Right Hook', 'righthook', Icons.rotate_right),
      ('Right Upper', 'rightupper', Icons.north),
      ('Right Body', 'rightbody', Icons.south),
    ];
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: _buildPunchColumn(
                  'LEFT',
                  leftPunches,
                  compact: true,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 6,
                child: Column(
                  children: [
                    _buildVideoCard(),
                    const SizedBox(height: 14),
                    _buildRoundCard(),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 2,
                child: _buildPunchColumn(
                  'RIGHT',
                  rightPunches,
                  compact: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          _buildComboSection(),
          const SizedBox(height: 18),
          _buildTrainingButton(),
          const SizedBox(height: 8),
          const Center(
            child: Text(
              'One focused 3-minute round',
              style: TextStyle(color: StrikrColors.textSecondary, fontSize: 12),
            ),
          ),
        ],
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
    final controller = _activeController;
    if (controller == null || !controller.value.isInitialized) {
      return ColoredBox(
        color: StrikrColors.backgroundDeep,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.videocam_off_outlined,
                  color: StrikrColors.textSecondary,
                  size: 28,
                ),
                const SizedBox(height: 8),
                Text(
                  _startupError ??
                      'Video unavailable. The workout controls remain available.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: StrikrColors.textSecondary),
                ),
              ],
            ),
          ),
        ),
      );
    }
    if (controller.value.hasError) {
      return const ColoredBox(
        color: StrikrColors.backgroundDeep,
        child: Center(
          child: Text(
            'This clip could not be played. Trying another source…',
            textAlign: TextAlign.center,
            style: TextStyle(color: StrikrColors.textSecondary),
          ),
        ),
      );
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
  const _PunchButton({
    required this.label,
    required this.icon,
    this.compact = false,
    this.onPressed,
  });

  final String label;
  final IconData icon;
  final bool compact;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final buttonStyle = OutlinedButton.styleFrom(
      foregroundColor: StrikrColors.textPrimary,
      backgroundColor: StrikrColors.surface,
      side: const BorderSide(color: StrikrColors.border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      padding: compact ? const EdgeInsets.symmetric(horizontal: 2) : null,
      textStyle: TextStyle(
        fontSize: compact ? 9 : 13,
        fontWeight: FontWeight.w700,
      ),
    );
    if (compact) {
      return OutlinedButton(
        onPressed: onPressed,
        style: buttonStyle,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14),
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
      );
    }
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 17),
      label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      style: buttonStyle,
    );
  }
}
