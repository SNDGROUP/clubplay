import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PlayerScreen extends StatefulWidget {
  final String id;

  const PlayerScreen({super.key, required this.id});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  final ValueNotifier<double> _progress = ValueNotifier<double>(0);
  final ValueNotifier<bool> _controlsVisible = ValueNotifier<bool>(true);
  final ValueNotifier<bool> _fullscreen = ValueNotifier<bool>(false);
  final ValueNotifier<double> _volume = ValueNotifier<double>(0.8);
  final ValueNotifier<double> _speed = ValueNotifier<double>(1.0);
  bool _buffering = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarBrightness: Brightness.dark,
        statusBarColor: Colors.black,
      ),
    );
    _timer = Timer(const Duration(seconds: 30), () {
      if (_progress.value < 1) {
        _progress.value = (_progress.value + 0.01).clamp(0, 1);
        setState(() => _buffering = _progress.value < 1);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _progress.dispose();
    _controlsVisible.dispose();
    _fullscreen.dispose();
    _volume.dispose();
    _speed.dispose();
    super.dispose();
  }

  void _toggleControls() {
    _controlsVisible.value = !_controlsVisible.value;
    if (_controlsVisible.value) {
      _restartHideTimer();
    }
  }

  void _restartHideTimer() {
    _timer?.cancel();
    _timer = Timer(const Duration(seconds: 5), () {
      if (_fullscreen.value || _progress.value < 1) {
        _controlsVisible.value = false;
      }
    });
  }

  void _changeSpeed(double speed) {
    _speed.value = speed;
    _controlsVisible.value = true;
    _restartHideTimer();
  }

  void _toggleFullscreen() {
    _fullscreen.value = !_fullscreen.value;
    setState(() {});
    _controlsVisible.value = true;
    _restartHideTimer();
  }

  void _seek(double value) {
    _progress.value = value;
    setState(() => _buffering = true);
    _restartHideTimer();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: ValueListenableBuilder<bool>(
          valueListenable: _fullscreen,
          builder: (context, fullscreen, _) {
            return Column(
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      // Área do vídeo (substituir por FlutterVideoPlayerController etc.)
                      const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.movie, size: 80, color: Colors.white38),
                            SizedBox(height: 12),
                            Text(
                              'Player de vídeo em desenvolvimento',
                              style: TextStyle(color: Colors.white54, fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                      ValueListenableBuilder<bool>(
                        valueListenable: _controlsVisible,
                        builder: (context, visible, _) {
                          if (!visible && !_buffering) {
                            return const SizedBox.shrink();
                          }
                          return Positioned(
                            top: 0,
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: _toggleControls,
                              child: Container(
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Color(0x66000000),
                                      Colors.transparent,
                                      Colors.transparent,
                                      Color(0xCC000000),
                                    ],
                                    stops: [0.0, 0.4, 0.7, 1.0],
                                  ),
                                ),
                                child: visible ? _buildControls(context) : _buildLoadingOverlay(),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                ValueListenableBuilder<bool>(
                  valueListenable: _controlsVisible,
                  valueListenable2: _fullscreen,
                  builder: (context, visible, _) {
                    return ValueListenableBuilder<double>(
                      valueListenable: _progress,
                      builder: (context, progress, _) {
                        if (!visible) {
                          return const SizedBox(height: 52);
                        }
                        return _buildBottomBar(context, progress);
                      },
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildControls(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.exit_to_app, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Título do Conteúdo',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.soundboard, color: Colors.white),
                onPressed: () {},
              ),
            ],
          ),
        ),
        _buildBottomBar(context, _progress.value),
      ],
    );
  }

  Widget _buildLoadingOverlay() {
    return const Center(
      child: CircularProgressIndicator(color: Colors.white),
    );
  }

  Widget _buildBottomBar(BuildContext context, double progress) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.replay_10, color: Colors.white),
              onPressed: () {},
            ),
            IconButton(
              icon: const Icon(Icons.play_arrow, color: Colors.white, size: 36),
              onPressed: () {},
            ),
            IconButton(
              icon: const Icon(Icons.fast_forward, color: Colors.white),
              onPressed: () {},
            ),
            const SizedBox(width: 16),
            Text(
              '00:00',
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
            Expanded(
              child: Slider(
                value: progress.clamp(0.0, 1.0),
                onChanged: _seek,
                min: 0,
                max: 1,
                activeColor: const Color(0xFF0EA5E9),
              ),
            ),
            Text(
              '${(progress * 120).floor().toString().padLeft(2, '0')} min',
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton(
              icon: const Icon(Icons.volume_up, color: Colors.white),
              onPressed: () {},
            ),
            IconButton(
              icon: const Icon(Icons.subtitles_outlined, color: Colors.white),
              onPressed: () {},
            ),
            IconButton(
              icon: Icon(_speed.value == 1.0 ? Icons.play_speed : Icons.play_speed, color: Colors.white),
              onPressed: () {},
            ),
            IconButton(
              icon: const Icon(Icons.fullscreen, color: Colors.white),
              onPressed: _toggleFullscreen,
            ),
          ],
        ),
      ],
    );
  }
}
