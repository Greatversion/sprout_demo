import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';
import 'package:sprout_for_toddler/models/ballon_model.dart';
import 'package:sprout_for_toddler/presenters/balloon_presenter.dart';
import 'package:sprout_for_toddler/services/audio_service.dart';

class BalloonPage extends StatefulWidget {
  const BalloonPage({super.key});

  @override
  State<BalloonPage> createState() => _BalloonPageState();
}

class _BalloonPageState extends State<BalloonPage> {
  late final AudioService _audio;
  late final BalloonPresenter _presenter;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _audio = AudioService();
    _presenter = BalloonPresenter(
      onUpdate: () { if (mounted) setState(() {}); },
      onGameOverSound: () => _audio.stopBgMusic(),
    );
    _audio.startBgMusic();
    WidgetsBinding.instance.addPostFrameCallback((_) => _presenter.startGame());
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _presenter.dispose();
    _audio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final pad = MediaQuery.of(context).padding;
    _presenter.updateDimensions(size.width, size.height, pad.top + 100);

    return Scaffold(
      body: Stack(
        children: [
          _buildBackground(),
          Positioned(
            top: pad.top + 10,
            left: 12,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
              ),
            ),
          ),
          _buildTitle(pad.top + 10),
          _buildToggle(pad.top + 10),
          if (!_presenter.gameOver) ...[
            _buildHeader(pad.top + 60),
            ..._presenter.bubbles.map((b) => _buildBubble(b, size.height)),
            ..._presenter.bursts.map(_buildBurst),
          ],
          if (_presenter.gameOver) _buildGameOver(),
        ],
      ),
    );
  }

  Widget _buildBackground() => Positioned.fill(
    child: Image.asset(
      _presenter.bgIndex == 0 ? 'assets/bg1.png' : 'assets/bg.png',
      fit: BoxFit.cover,
    ),
  );

  Widget _buildTitle(double top) {
    return Positioned(
      top: top,
      left: 0, right: 0,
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

  Widget _buildToggle(double top) {
    return Positioned(
      top: top,
      right: 10,
      child: IconButton(
        icon: Icon(
          _presenter.bgIndex == 0 ? Icons.toggle_on_rounded : Icons.toggle_off_outlined,
          color: Colors.deepOrangeAccent,
          size: 80,
        ),
        onPressed: _presenter.toggleBackground,
      ),
    );
  }

  Widget _buildHeader(double top) {
    return Positioned(
      top: top + 25,
      left: 0, right: 0,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.timer, color: Colors.deepOrangeAccent, size: 34),
          const SizedBox(width: 8),
          Text(_presenter.timeDisplay,
              style: const TextStyle(
                  fontSize: 30, fontWeight: FontWeight.bold, color: Colors.deepOrangeAccent)),
          const SizedBox(width: 24),
          const Icon(Icons.star, color: Colors.amber, size: 34),
          const SizedBox(width: 8),
          Text('${_presenter.score}',
              style: const TextStyle(
                  fontSize: 30, fontWeight: FontWeight.bold, color: Colors.deepOrangeAccent)),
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
        onTapDown: (_) => _presenter.popBubble(bubble),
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
                    fontSize: 40, fontWeight: FontWeight.bold, color: Colors.deepOrangeAccent)),
            const SizedBox(height: 20),
            Text("Score: ${_presenter.score}",
                style: const TextStyle(fontSize: 32, color: Colors.deepOrangeAccent)),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: () {
                _audio.startBgMusic();
                _presenter.startGame();
              },
              icon: const Icon(Icons.refresh),
              label: const Text("Play Again"),
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.deepOrangeAccent,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                textStyle: const TextStyle(fontSize: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
