import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:lottie/lottie.dart';
import 'package:sprout_for_toddler/presenters/scavenger_presenter.dart';
import 'package:sprout_for_toddler/services/audio_service.dart';
import 'package:sprout_for_toddler/services/camera_service.dart';
import 'package:sprout_for_toddler/services/ml_service.dart';
import 'package:sprout_for_toddler/views/widgets/category_card.dart';

class ScavengerPage extends StatefulWidget {
  final CameraDescription camera;
  const ScavengerPage({super.key, required this.camera});

  @override
  State<ScavengerPage> createState() => _ScavengerPageState();
}

class _ScavengerPageState extends State<ScavengerPage>
    with WidgetsBindingObserver, TickerProviderStateMixin {
  late final CameraService _cameraService;
  late final MlService _mlService;
  late final AudioService _audioService;
  late final ScavengerPresenter _presenter;

  bool _cameraReady = false;
  late AnimationController _popController;
  late Animation<double> _popAnimation;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  late AnimationController _congoController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _cameraService = CameraService();
    _mlService = MlService();
    _audioService = AudioService();

    _presenter = ScavengerPresenter(
      cameraService: _cameraService,
      mlService: _mlService,
      audioService: _audioService,
      onUpdate: () { if (mounted) setState(() {}); },
      onMatchFound: () {
        _popController.reset();
        _popController.forward();
        _congoController.reset();
        _congoController.forward();
      },
      onRewardReady: () => _showRewardDialog(),
    );

    _popController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _popAnimation = CurvedAnimation(parent: _popController, curve: Curves.elasticOut);

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.92, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _congoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _congoController.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() => _presenter.showCongo = false);
      }
    });

    _initCamera();
    _presenter.init();
  }

  Future<void> _initCamera() async {
    try {
      await _cameraService.initCamera(widget.camera);
      if (mounted) setState(() => _cameraReady = true);
    } catch (e) {
      if (mounted) {
        Future.delayed(const Duration(seconds: 1), _initCamera);
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pulseController.dispose();
    _congoController.dispose();
    _popController.dispose();
    _cameraService.dispose();
    _mlService.close();
    _audioService.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _cameraService.pausePreview();
      _audioService.stopBgMusic();
    } else if (state == AppLifecycleState.resumed) {
      _cameraService.resumePreview();
      _audioService.startBgLoop();
    }
  }

  void _showRewardDialog() {
    _audioService.playTap();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: Stack(
            children: [
              Positioned.fill(
                child: Lottie.asset('assets/congo.json',
                    fit: BoxFit.cover, repeat: true),
              ),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF7540EE).withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(30),
                ),
                padding: const EdgeInsets.all(30),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🌟 COMPLETED! 🌟',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Text(_presenter.categories.map((c) => c.emoji).join('  '),
                        style: const TextStyle(fontSize: 36)),
                    const SizedBox(height: 16),
                    ..._presenter.categories.map((c) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text('${c.emoji} ${c.found}/${c.target}',
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 18)),
                        )),
                    const SizedBox(height: 8),
                    const Text('🎉 Amazing Explorer! 🎉',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white, fontSize: 18)),
                    const SizedBox(height: 30),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFEE440),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20))),
                      onPressed: () {
                        _congoController.reset();
                        _presenter.resetGame();
                        Navigator.pop(ctx);
                      },
                      child: const Padding(
                        padding:
                            EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        child: Text('Play Again!',
                            style: TextStyle(
                                color: Color(0xFF7540EE),
                                fontWeight: FontWeight.bold,
                                fontSize: 18)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final presenter = _presenter;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF6E5),
      body: Stack(
        children: [
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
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
          Positioned.fill(
            child: Image.asset('assets/bg2.png', fit: BoxFit.cover),
          ),
          Positioned(
            top: MediaQuery.of(context).size.height * 0.37,
            bottom: MediaQuery.of(context).size.height * 0.055,
            left: MediaQuery.of(context).size.height * 0.05,
            right: MediaQuery.of(context).size.height * 0.05,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: _cameraReady && _cameraService.controller != null
                  ? CameraPreview(_cameraService.controller!)
                  : const Center(child: CircularProgressIndicator()),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Scavenger Hunt',
                              style: TextStyle(
                                  fontSize: 43,
                                  letterSpacing: 2.4,
                                  color: Color.fromARGB(255, 14, 4, 4))),
                          Text('⭐ ${presenter.totalFound} / ${presenter.totalTarget}',
                              style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFFF5964))),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ...presenter.categories.map((c) => CategoryCard(category: c)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: MediaQuery.of(context).size.height * 0.06,
            left: MediaQuery.of(context).size.height * 0.05,
            right: MediaQuery.of(context).size.height * 0.05,
            child: Column(children: [
              Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 60,
                      child: presenter.burstEmoji.isNotEmpty
                          ? AnimatedBuilder(
                              animation: _popAnimation,
                              builder: (context, child) => Transform.scale(
                                scale: 0.5 + _popAnimation.value * 0.5,
                                child: Text(presenter.burstEmoji,
                                    style: const TextStyle(fontSize: 48)),
                              ),
                            )
                          : Center(
                              child: Text(presenter.hintEmoji,
                                  style: const TextStyle(fontSize: 32))),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: presenter.onCapturePressed,
                child: AnimatedBuilder(
                  animation: _pulseAnimation,
                  builder: (context, child) => Transform.scale(
                    scale: _pulseAnimation.value,
                    child: child,
                  ),
                  child: CircleAvatar(
                    radius: 60,
                    backgroundColor:
                        presenter.isProcessing ? Colors.grey : const Color(0xFFFF5964),
                    child: presenter.isProcessing
                        ? const SizedBox(
                            width: 40, height: 40,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 4))
                        : const Icon(Icons.camera_alt, color: Colors.white, size: 48),
                  ),
                ),
              ),
            ]),
          ),
          Positioned(
            right: 0,
            bottom: 100,
            child: Image.asset('assets/sticker.png', width: 220, height: 220),
          ),
          if (presenter.showCongo)
            Positioned.fill(
              child: IgnorePointer(
                child: Lottie.asset(
                  'assets/congo.json',
                  controller: _congoController,
                  fit: BoxFit.cover,
                  repeat: false,
                  onLoaded: (composition) {
                    _congoController.duration = composition.duration;
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}
