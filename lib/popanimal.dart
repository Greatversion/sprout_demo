import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:sprout_for_toddler/home.dart';
import 'package:sprout_for_toddler/models/ballon_model.dart';

class PopScreen extends StatefulWidget {
  const PopScreen({super.key});

  @override
  State<PopScreen> createState() => _PopScreenState();
}

class _PopScreenState extends State<PopScreen> {
  final List<BubbleModel> _bubbles = [];
  final List<BurstAnimation> _bursts = [];
  final List<String> _animals = [
    '🐱',
    '🐶',
    '🦊',
    '🦁',
    '🐸',
    '🦄',
    '🐼',
    '🐰',
    '🐨',
    '🦉'
  ];
  final List<String> _fruits = ['🍎', '🍌', '🍊', '🍇', '🍓', '🍉', '🍑', '🍒'];
  final List<String> _vehicles = [
    '🚗',
    '🚕',
    '🚌',
    '🏎️',
    '🚓',
    '🚑',
    '✈️',
    '🚀'
  ];
  List<String> get _allEmojis => [..._animals, ..._fruits, ..._vehicles];
  final List<Color> _colors = [
    Colors.redAccent,
    Colors.blueAccent,
    Colors.green,
    Colors.purpleAccent,
    Colors.orangeAccent,
  ];

  Timer? _gameTimer;
  bool _gameOver = false;
  int _score = 0;
  int _remainingSeconds = 60;
  double _screenWidth = 400;
  double _screenHeight = 800;
  double _headerBottom = 150;
  int _bgIndex = 0;
  final AudioPlayer _bgPlayer = AudioPlayer();
  final AudioPlayer _tapPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    WidgetsBinding.instance.addPostFrameCallback((_) => _startGame());
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _gameTimer?.cancel();
    _bgPlayer.dispose();
    _tapPlayer.dispose();
    super.dispose();
  }

  void _startGame() {
    _gameOver = false;
    _score = 0;
    _remainingSeconds = 60;
    _bubbles.clear();
    _bursts.clear();
    _bgPlayer.stop();
    _bgPlayer.setReleaseMode(ReleaseMode.loop);
    _bgPlayer.play(
      volume: 0.4,
      AssetSource('bg.wav'),
      mode: PlayerMode.mediaPlayer,
      ctx: AudioContext(
        android: AudioContextAndroid(audioFocus: AndroidAudioFocus.none),
      ),
    );
    for (int i = 0; i < 15; i++) {
      _spawnBubble();
    }
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds <= 0) {
        timer.cancel();
        _bgPlayer.stop();
        setState(() => _gameOver = true);
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  void _spawnBubble() {
    if (_gameOver) return;
    final random = Random();
    setState(() {
      _bubbles.add(BubbleModel(
        id: DateTime.now().microsecondsSinceEpoch + random.nextInt(1000),
        emoji: _allEmojis[random.nextInt(_allEmojis.length)],
        color: _colors[random.nextInt(_colors.length)],
        size: random.nextDouble() * 40 + 90,
        top: random.nextDouble() * (_screenHeight - _headerBottom - 40) +
            _headerBottom,
        left: random.nextDouble() * (_screenWidth - 80) + 5,
      ));
    });
  }

  void _popBubble(BubbleModel bubble) {
    if (_gameOver) return;
    HapticFeedback.lightImpact();
    _tapPlayer.stop().then((_) =>
        _tapPlayer.play(AssetSource('tap.wav'), mode: PlayerMode.lowLatency));
    final bool isAnimal = _animals.contains(bubble.emoji);
    setState(() {
      if (isAnimal) _score++;
      _bubbles.removeWhere((b) => b.id == bubble.id);
      _bursts.add(BurstAnimation(
          id: bubble.id,
          top: bubble.top,
          left: bubble.left,
          size: bubble.size));
    });
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        setState(() => _bursts.removeWhere((b) => b.id == bubble.id));
      }
    });
    _spawnBubble();
  }

  String get _timeDisplay {
    final min = _remainingSeconds ~/ 60;
    final sec = _remainingSeconds % 60;
    return '${min.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final pad = MediaQuery.of(context).padding;
    _screenWidth = size.width;
    _screenHeight = size.height;
    _headerBottom = pad.top + 100;

    return Scaffold(
      body: Stack(
        children: [
          buildBackground(),
          _buildTitle(pad.top + 10),
          buildToggle(pad.top + 10),
          if (!_gameOver) ...[
            _buildHeader(pad.top + 60),
            ..._bubbles.map((b) => _buildBubble(b, size.height)),
            ..._bursts.map(_buildBurst),
          ],
          if (_gameOver) _buildGameOver(),
        ],
      ),
    );
  }

  Widget buildBackground() => Positioned.fill(
        child: Image.asset(
          _bgIndex == 0 ? 'assets/bg1.png' : 'assets/bg.png',
          fit: BoxFit.cover,
        ),
      );

  Widget _buildTitle(double top) {
    return Positioned(
      top: top,
      left: 0,
      right: 0,
      child: const Text(
        "Tap and Pop! 💥",
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 48,
          letterSpacing: 1.57,
          fontWeight: FontWeight.bold,
          color: Colors.deepOrangeAccent,
        ),
      ),
    );
  }

  Widget buildToggle(double top) {
    return Positioned(
      top: top,
      right: 10,
      child: IconButton(
        icon: Icon(
          _bgIndex == 0 ? Icons.toggle_on_rounded : Icons.toggle_off_outlined,
          color: Colors.deepOrangeAccent,
          size: 80,
        ),
        onPressed: () => setState(() => _bgIndex = _bgIndex == 0 ? 1 : 0),
      ),
    );
  }

  Widget _buildHeader(double top) {
    return Positioned(
      top: top + 25,
      left: 0,
      right: 0,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.timer, color: Colors.deepOrangeAccent, size: 34),
          const SizedBox(width: 8),
          Text(_timeDisplay,
              style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepOrangeAccent)),
          const SizedBox(width: 24),
          const Icon(Icons.star, color: Colors.amber, size: 34),
          const SizedBox(width: 8),
          Text('$_score',
              style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepOrangeAccent)),
        ],
      ),
    );
  }

  Widget _buildBubble(BubbleModel bubble, double screenHeight) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: screenHeight + 50, end: bubble.top),
      duration: const Duration(milliseconds: 1200),
      curve: Curves.easeOutCubic,
      builder: (context, top, child) =>
          Positioned(top: top, left: bubble.left, child: child!),
      child: GestureDetector(
        onTapDown: (_) => _popBubble(bubble),
        child: AnimatedScale(
          duration: const Duration(milliseconds: 300),
          scale: 1.15,
          curve: Curves.elasticOut,
          child: Container(
            width: bubble.size * 1.1,
            height: bubble.size * 1.1,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 0.9,
                colors: [
                  Colors.white.withValues(alpha: 0.9),
                  bubble.color.withValues(alpha: 0.85),
                  bubble.color,
                ],
              ),
            ),
            alignment: Alignment.center,
            child: Text(bubble.emoji,
                style: TextStyle(fontSize: bubble.size * 0.65)),
          ),
        ),
      ),
    );
  }

  Widget _buildBurst(BurstAnimation burst) {
    return Positioned(
      top: burst.top,
      left: burst.left,
      child: SizedBox(
        width: burst.size * 1.2,
        height: burst.size * 1.2,
        child: Lottie.asset('assets/burst.json', animate: true),
      ),
    );
  }

  Widget _buildGameOver() {
    return Positioned.fill(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Time's Up! 🎉",
                style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepOrangeAccent)),
            const SizedBox(height: 20),
            Text("Score: $_score",
                style: const TextStyle(
                    fontSize: 32, color: Colors.deepOrangeAccent)),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: () => setState(() => _startGame()),
              icon: const Icon(Icons.refresh),
              label: const Text("Play Again"),
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.deepOrangeAccent,
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                textStyle: const TextStyle(fontSize: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
