import 'package:firebase_storage/firebase_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../../theme/strikr_theme.dart';
import '../../widgets/fitness_ui.dart';

class TutorialVideoSection extends StatefulWidget {
  const TutorialVideoSection({required this.storagePath, super.key});

  final String storagePath;

  @override
  State<TutorialVideoSection> createState() => _TutorialVideoSectionState();
}

class _TutorialVideoSectionState extends State<TutorialVideoSection> {
  late Future<List<_TutorialClip>> _clips;

  @override
  void initState() {
    super.initState();
    _clips = _loadClips();
  }

  Future<List<_TutorialClip>> _loadClips() async {
    final result = await FirebaseStorage.instance.ref(widget.storagePath).listAll();
    final clips = <_TutorialClip>[];
    for (final item in result.items) {
      final name = item.name.toLowerCase();
      if (!name.endsWith('.mp4') &&
          !name.endsWith('.m4v') &&
          !name.endsWith('.mov') &&
          !name.endsWith('.webm')) {
        continue;
      }
      clips.add(_TutorialClip(
        name: item.name.replaceFirst(RegExp(r'\.[^.]+$'), '').replaceAll('_', ' '),
        url: await item.getDownloadURL(),
      ));
    }
    return clips;
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<_TutorialClip>>(
        future: _clips,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasError) {
            return const _TutorialMessage(
              icon: Icons.cloud_off_outlined,
              text: 'Tutorials could not load. Check Firebase Storage access.',
            );
          }
          final clips = snapshot.data ?? const <_TutorialClip>[];
          if (clips.isEmpty) {
            return _TutorialMessage(
              icon: Icons.video_library_outlined,
              text: 'Tutorial videos coming soon. Upload MP4 videos to:\n${widget.storagePath}/',
            );
          }
          return Column(
            children: [
              for (final clip in clips) ...[
                _TutorialVideoPlayer(clip: clip),
                if (clip != clips.last) const SizedBox(height: 12),
              ],
            ],
          );
        },
      );
}

class _TutorialClip {
  const _TutorialClip({required this.name, required this.url});

  final String name;
  final String url;
}

class _TutorialVideoPlayer extends StatefulWidget {
  const _TutorialVideoPlayer({required this.clip});

  final _TutorialClip clip;

  @override
  State<_TutorialVideoPlayer> createState() => _TutorialVideoPlayerState();
}

class _TutorialVideoPlayerState extends State<_TutorialVideoPlayer> {
  late final VideoPlayerController _controller;
  late final Future<void> _initialized;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.clip.url));
    _initialized = _controller.initialize();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FitnessCard(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.clip.name,
              style: const TextStyle(
                color: StrikrColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 9),
            FutureBuilder<void>(
              future: _initialized,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const _TutorialMessage(
                    icon: Icons.error_outline_rounded,
                    text: 'This tutorial video could not be played.',
                  );
                }
                if (snapshot.connectionState != ConnectionState.done) {
                  return const SizedBox(
                    height: 150,
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                return ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: ColoredBox(
                    color: Colors.black,
                    child: Column(
                      children: [
                        AspectRatio(
                          aspectRatio: _controller.value.aspectRatio == 0
                              ? 16 / 9
                              : _controller.value.aspectRatio,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              VideoPlayer(_controller),
                              ValueListenableBuilder<VideoPlayerValue>(
                                valueListenable: _controller,
                                builder: (context, value, _) =>
                                    IconButton.filledTonal(
                                  tooltip: value.isPlaying
                                      ? 'Pause video'
                                      : 'Play video',
                                  onPressed: () => value.isPlaying
                                      ? _controller.pause()
                                      : _controller.play(),
                                  icon: Icon(
                                    value.isPlaying
                                        ? Icons.pause_rounded
                                        : Icons.play_arrow_rounded,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        VideoProgressIndicator(
                          _controller,
                          allowScrubbing: true,
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          colors: const VideoProgressColors(
                            playedColor: StrikrColors.accent,
                            bufferedColor: StrikrColors.textSecondary,
                            backgroundColor: StrikrColors.border,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      );
}

class _TutorialMessage extends StatelessWidget {
  const _TutorialMessage({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: StrikrColors.surfaceRaised,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, color: StrikrColors.accent, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  color: StrikrColors.textSecondary,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      );
}
