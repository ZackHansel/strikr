import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'dart:async';

class BoxingTrainerPage extends StatefulWidget {
  const BoxingTrainerPage({super.key});

  @override
  State<BoxingTrainerPage> createState() => _BoxingTrainerPageState();
}

class _BoxingTrainerPageState extends State<BoxingTrainerPage> {
  late VideoPlayerController _activeController;
  late VideoPlayerController _nextController;
  bool isLoading = true;
  String? errorMessage;
  bool _showCombos = false;

  final String idlePath = "assets/boxing_videos/idle.mp4";
  final String jabPath = "assets/boxing_videos/jab.mp4";
  final String crossPath = "assets/boxing_videos/cross.mp4";
  final String leftHookPath = "assets/boxing_videos/lefthook.mp4";
  final String rightHookPath = "assets/boxing_videos/righthook.mp4";
  final String leftUpperPath = "assets/boxing_videos/leftupper.mp4";
  final String rightUpperPath = "assets/boxing_videos/rightupper.mp4";
  final String leftBodyPath = "assets/boxing_videos/leftbody.mp4";
  final String rightBodyPath = "assets/boxing_videos/rightbody.mp4";

  final List<Map<String, dynamic>> comboList = [
    {"name": "Combo 1: Jab → Cross", "moves": ["jab", "cross"]},
    {"name": "Combo 2: Jab → L Hook", "moves": ["jab", "lefthook"]},
    {"name": "Combo 3: Cross → R Hook", "moves": ["cross", "righthook"]},
    {"name": "Combo 4: Jab → Cross → R Hook", "moves": ["jab", "cross", "righthook"]},
  ];

  @override
  void initState() {
    super.initState();
    _initPlayers();
  }

  Future<void> _initPlayers() async {
    try {
      _activeController = VideoPlayerController.asset(idlePath);
      _nextController = VideoPlayerController.asset(idlePath);

      await Future.wait([
        _activeController.initialize(),
        _nextController.initialize(),
      ]);

      _activeController.setLooping(true);
      _activeController.play();

      setState(() {
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });
    }
  }

  String _getVideoPath(String moveName) {
    switch (moveName) {
      case "jab":
        return jabPath;
      case "cross":
        return crossPath;
      case "lefthook":
        return leftHookPath;
      case "righthook":
        return rightHookPath;
      case "leftupper":
        return leftUpperPath;
      case "rightupper":
        return rightUpperPath;
      case "leftbody":
        return leftBodyPath;
      case "rightbody":
        return rightBodyPath;
      default:
        return idlePath;
    }
  }

  Future<void> _playNewVideo(String videoPath, {bool loop = false}) async {
    try {
      await _nextController.dispose();
      _nextController = VideoPlayerController.asset(videoPath);
      await _nextController.initialize();

      if (loop) {
        _nextController.setLooping(true);
      } else {
        _nextController.setLooping(false);
      }

      setState(() {
        final temp = _activeController;
        _activeController = _nextController;
        _nextController = temp;
      });

      await _activeController.play();
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
      });
    }
  }

  Future<void> _waitForVideoEnd() async {
    Completer<void> completer = Completer<void>();
    late void Function() listener;
    listener = () {
      final value = _activeController.value;
      if (value.position >= value.duration) {
        _activeController.removeListener(listener);
        completer.complete();
      }
    };
    _activeController.addListener(listener);
    return completer.future;
  }

  Future<void> _playSinglePunch(String path) async {
    await _playNewVideo(path, loop: false);
    await _waitForVideoEnd();
    await _playNewVideo(idlePath, loop: true);
  }

  Future<void> _playCombo(List<String> moves) async {
    for (int i = 0; i < moves.length; i++) {
      final path = _getVideoPath(moves[i]);
      await _playNewVideo(path, loop: false);
      await _waitForVideoEnd();
    }
    await _playNewVideo(idlePath, loop: true);
  }

  @override
  void dispose() {
    _activeController.dispose();
    _nextController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            flex: _showCombos ? 3 : 5,
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : errorMessage != null
                    ? Center(
                        child: Text(
                          "Error: $errorMessage",
                          textAlign: TextAlign.center,
                        ),
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // LEFT BUTTONS
                          Expanded(
                            flex: 1,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 80,
                                  child: ElevatedButton(
                                    onPressed: () => _playSinglePunch(jabPath),
                                    child: const Text("Jab"),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                SizedBox(
                                  width: 80,
                                  child: ElevatedButton(
                                    onPressed: () => _playSinglePunch(leftHookPath),
                                    child: const Text("L Hook"),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                SizedBox(
                                  width: 80,
                                  child: ElevatedButton(
                                    onPressed: () => _playSinglePunch(leftUpperPath),
                                    child: const Text("L Upper"),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                SizedBox(
                                  width: 80,
                                  child: ElevatedButton(
                                    onPressed: () => _playSinglePunch(leftBodyPath),
                                    child: const Text("L Body"),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // CENTER BOXER
                          Expanded(
                            flex: 4,
                            child: Center(
                              child: VideoPlayer(_activeController),
                            ),
                          ),

                          // RIGHT BUTTONS
                          Expanded(
                            flex: 1,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 80,
                                  child: ElevatedButton(
                                    onPressed: () => _playSinglePunch(crossPath),
                                    child: const Text("Cross"),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                SizedBox(
                                  width: 80,
                                  child: ElevatedButton(
                                    onPressed: () => _playSinglePunch(rightHookPath),
                                    child: const Text("R Hook"),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                SizedBox(
                                  width: 80,
                                  child: ElevatedButton(
                                    onPressed: () => _playSinglePunch(rightUpperPath),
                                    child: const Text("R Upper"),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                SizedBox(
                                  width: 80,
                                  child: ElevatedButton(
                                    onPressed: () => _playSinglePunch(rightBodyPath),
                                    child: const Text("R Body"),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
          ),
          GestureDetector(
            onTap: () {
              setState(() {
                _showCombos = !_showCombos;
              });
            },
            child: Container(
              width: double.infinity,
              color: Colors.lime,
              padding: const EdgeInsets.all(16),
              child: Text(
                _showCombos
                    ? "Tap to close combos list"
                    : "Tap to open scrollable combos list",
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          if (_showCombos)
            Expanded(
              flex: 2,
              child: ListView.builder(
                itemCount: comboList.length,
                itemBuilder: (context, index) {
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: ListTile(
                      title: Text(comboList[index]["name"]),
                      trailing: const Icon(Icons.play_arrow),
                      onTap: () {
                        final selectedMoves = comboList[index]["moves"];
                        _playCombo(List<String>.from(selectedMoves));
                      },
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
