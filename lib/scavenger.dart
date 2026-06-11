import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:lottie/lottie.dart';

class Category {
  final String emoji;
  final String name;
  final Color color;
  final List<String> keywords;
  final int target;
  int found;

  Category({
    required this.emoji,
    required this.name,
    required this.color,
    required this.keywords,
    required this.target,
    this.found = 0,
  });

  bool get complete => found >= target;
}

class ScavengerHuntScreen extends StatefulWidget {
  final CameraDescription camera;
  const ScavengerHuntScreen({super.key, required this.camera});

  @override
  State<ScavengerHuntScreen> createState() => _ScavengerHuntScreenState();
}

class _ScavengerHuntScreenState extends State<ScavengerHuntScreen>
    with WidgetsBindingObserver, TickerProviderStateMixin {
  CameraController? _controller;
  bool _cameraReady = false;
  late ImageLabeler _imageLabeler;
  final AudioPlayer _sfxPlayer = AudioPlayer();
  final AudioPlayer _bgPlayer = AudioPlayer();

  final List<Category> _categories = [
    Category(
      emoji: '🍎',
      name: 'Fruits',
      target: 5,
      color: const Color.fromARGB(255, 250, 0, 0),
      keywords: [
        'apple',
        'banana',
        'grape',
        'orange',
        'lemon',
        'strawberry',
        'mango',
        'pineapple',
        'peach',
        'pear',
        'cherry',
        'kiwi',
        'plum',
        'watermelon',
        'melon',
        'berry',
        'fruit',
        'produce'
      ],
    ),
    Category(
      emoji: '🐶',
      name: 'Animals',
      target: 5,
      color: const Color.fromARGB(255, 0, 253, 185),
      keywords: [
        'dog',
        'cat',
        'bird',
        'horse',
        'cow',
        'fish',
        'rabbit',
        'turtle',
        'frog',
        'animal',
        'mammal',
        'pet',
        'insect',
        'butterfly',
        'bee',
        'bear',
        'lion',
        'tiger',
        'elephant',
        'monkey',
        'duck',
        'hen'
      ],
    ),
    Category(
      emoji: '📺',
      name: 'Electronics',
      target: 5,
      color: Colors.pink,
      keywords: [
        'television',
        'tv',
        'laptop',
        'computer',
        'phone',
        'tablet',
        'camera',
        'radio',
        'microwave',
        'printer',
        'speaker',
        'headphone',
        'remote',
        'keyboard',
        'mouse',
        'monitor',
        'screen',
        'charger',
        'electronic',
        'device',
        'appliance'
      ],
    ),
  ];

  bool _isProcessing = false;
  bool _showCongo = false;
  int get _totalFound => _categories.fold(0, (sum, c) => sum + c.found);
  int get _totalTarget => _categories.fold(0, (sum, c) => sum + c.target);
  String _burstEmoji = '';
  String _hintEmoji = '🔍';

  late AnimationController _popController;
  late Animation<double> _popAnimation;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  late AnimationController _congoController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    WidgetsBinding.instance.addPostFrameCallback((_) => _initCamera());

    _imageLabeler = ImageLabeler(options: ImageLabelerOptions());

    _popController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _popAnimation =
        CurvedAnimation(parent: _popController, curve: Curves.elasticOut);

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
        setState(() => _showCongo = false);
      }
    });

    _bgPlayer.setReleaseMode(ReleaseMode.loop);
    _bgPlayer.play(
      volume: 0.4,
      AssetSource('bg.wav'),
      mode: PlayerMode.mediaPlayer,
      ctx: AudioContext(
        android: AudioContextAndroid(audioFocus: AndroidAudioFocus.none),
      ),
    );
  }

  Future<void> _initCamera() async {
    try {
      final ctrl = CameraController(
        widget.camera,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await ctrl.initialize();
      if (!mounted) {
        ctrl.dispose();
        return;
      }
      setState(() {
        _controller = ctrl;
        _cameraReady = true;
      });
      debugPrint("Camera ready: ${ctrl.value.previewSize}");
    } catch (e) {
      debugPrint("Camera init failed: $e — retrying...");
      if (!mounted) return;
      Future.delayed(const Duration(seconds: 1), _initCamera);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pulseController.dispose();
    _congoController.dispose();
    _popController.dispose();
    try {
      _controller?.dispose();
    } catch (_) {}
    try {
      _imageLabeler.close();
    } catch (_) {}
    _sfxPlayer.dispose();
    _bgPlayer.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final ctrl = _controller;
    if (ctrl == null || !ctrl.value.isInitialized) return;
    if (state == AppLifecycleState.paused) {
      try {
        ctrl.pausePreview();
      } catch (_) {}
      _bgPlayer.stop();
    } else if (state == AppLifecycleState.resumed) {
      try {
        ctrl.resumePreview();
      } catch (_) {}
      _bgPlayer.setReleaseMode(ReleaseMode.loop);
      _bgPlayer.play(
        volume: 0.4,
        AssetSource('bg.wav'),
        mode: PlayerMode.mediaPlayer,
        ctx: AudioContext(
          android: AudioContextAndroid(audioFocus: AndroidAudioFocus.none),
        ),
      );
    }
  }

  Future<void> _captureAndAnalyze() async {
    final ctrl = _controller;
    if (_isProcessing || _totalFound >= _totalTarget) return;
    if (ctrl == null || !ctrl.value.isInitialized) return;

    setState(() {
      _isProcessing = true;
      _hintEmoji = '🤔';
      _burstEmoji = '';
    });

    try {
      final XFile photo = await ctrl.takePicture();
      final inputImage = InputImage.fromFilePath(photo.path);
      final labels = await _imageLabeler.processImage(inputImage);

      debugPrint(
          'Labels: ${labels.map((l) => '${l.label} (${(l.confidence * 100).toStringAsFixed(0)}%)')}');

      String? matchedCat;
      for (var label in labels) {
        final text = label.label.toLowerCase();
        for (var cat in _categories) {
          if (cat.found < cat.target &&
              cat.keywords.any((kw) => text.contains(kw))) {
            matchedCat = cat.name;
            break;
          }
        }
        if (matchedCat != null) break;
      }

      if (!mounted) return;

      if (matchedCat != null) {
        final cat = _categories.firstWhere((c) => c.name == matchedCat);
        cat.found++;

        _sfxPlayer.stop().then((_) => _sfxPlayer.play(AssetSource('yay.wav'),
            mode: PlayerMode.lowLatency));
        _popController.reset();
        _popController.forward();

        _congoController.reset();
        _congoController.forward();
        setState(() {
          _burstEmoji = cat.emoji;
          _showCongo = true;
          _hintEmoji = '';
          if (_totalFound >= _totalTarget) {
            Future.delayed(const Duration(seconds: 1), _showRewardDialog);
          }
        });
      } else {
        setState(() {
          _hintEmoji = '🔍';
        });
      }
    } catch (e) {
      debugPrint('Error: $e');
      if (!mounted) return;
      setState(() {
        _hintEmoji = '📷';
      });
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  void _showRewardDialog() {
    _bgPlayer.stop();
    _sfxPlayer.stop().then((_) =>
        _sfxPlayer.play(AssetSource('tap.wav'), mode: PlayerMode.lowLatency));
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
                    Text(_categories.map((c) => c.emoji).join('  '),
                        style: const TextStyle(fontSize: 36)),
                    const SizedBox(height: 16),
                    ..._categories.map((c) => Padding(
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
                        for (var cat in _categories) {
                          cat.found = 0;
                        }
                        _congoController.reset();
                        _bgPlayer.stop();
                        _bgPlayer.setReleaseMode(ReleaseMode.loop);
                        _bgPlayer.play(
                          volume: 0.4,
                          AssetSource('bg.wav'),
                          mode: PlayerMode.mediaPlayer,
                          ctx: AudioContext(
                            android: AudioContextAndroid(
                                audioFocus: AndroidAudioFocus.none),
                          ),
                        );
                        setState(() {
                          _burstEmoji = '';
                          _hintEmoji = '🔍';
                          _showCongo = false;
                        });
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
                child:
                    const Icon(Icons.arrow_back, color: Colors.white, size: 24),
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
              child: _cameraReady && _controller != null
                  ? CameraPreview(_controller!)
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
                                  // fontWeight: FontWeight.bold,
                                  color: Color.fromARGB(255, 14, 4, 4))),
                          Text('⭐ $_totalFound / $_totalTarget',
                              style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFFF5964))),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ..._categories.map(_buildCategoryCard),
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
                padding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                // color: const Color(0xFFFFF6E5),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 60,
                      child: _burstEmoji.isNotEmpty
                          ? AnimatedBuilder(
                              animation: _popAnimation,
                              builder: (context, child) => Transform.scale(
                                scale: 0.5 + _popAnimation.value * 0.5,
                                child: Text(_burstEmoji,
                                    style: const TextStyle(fontSize: 48)),
                              ),
                            )
                          : Center(
                              child: Text(_hintEmoji,
                                  style: const TextStyle(fontSize: 32))),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: _captureAndAnalyze,
                child: AnimatedBuilder(
                  animation: _pulseAnimation,
                  builder: (context, child) => Transform.scale(
                    scale: _pulseAnimation.value,
                    child: child,
                  ),
                  child: CircleAvatar(
                    radius: 60,
                    backgroundColor:
                        _isProcessing ? Colors.grey : const Color(0xFFFF5964),
                    child: _isProcessing
                        ? const SizedBox(
                            width: 40,
                            height: 40,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 4))
                        : const Icon(Icons.camera_alt,
                            color: Colors.white, size: 48),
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
          if (_showCongo)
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

  Widget _buildCategoryCard(Category cat) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3.5),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: cat.color.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cat.color.withValues(alpha: 0.4), width: 2),
      ),
      child: Row(
        children: [
          Text(cat.emoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(cat.name,
                    style: TextStyle(
                        letterSpacing: 1.5,
                        fontSize: 21,
                        fontWeight: FontWeight.w400,
                        color: Colors.white)),
                const SizedBox(height: 4),
                Row(
                  children: List.generate(cat.target, (i) {
                    final filled = i < cat.found;
                    return Container(
                      margin: const EdgeInsets.only(right: 6),
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: filled ? cat.color : Colors.transparent,
                        border: Border.all(color: Colors.white, width: 2.5),
                      ),
                      child: filled
                          ? const Icon(Icons.circle,
                              size: 14, color: Colors.yellowAccent)
                          : null,
                    );
                  }),
                ),
              ],
            ),
          ),
          Text('${cat.found}/${cat.target}',
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.bold, color: cat.color)),
        ],
      ),
    );
  }
}
