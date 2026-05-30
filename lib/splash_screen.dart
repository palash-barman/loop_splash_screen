import 'dart:math';
import 'package:flutter/material.dart';
import 'logo_painter.dart';
import 'particle_emitter.dart';

class SplashScreen extends StatefulWidget {
  final Widget? nextScreen;
  const SplashScreen({super.key, this.nextScreen});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _drawController;
  late AnimationController _pulseController;
  late AnimationController _textController;
  late AnimationController _blobController;

  late Animation<double> _drawAnimation;
  late Animation<double> _pulseScaleAnimation;
  late Animation<double> _pulseGlowAnimation;
  late Animation<double> _textOpacityAnimation;
  late Animation<double> _textSpacingAnimation;

  Offset _tipPosition = Offset.zero;
  bool _particlesActive = true;

  @override
  void initState() {
    super.initState();

    // 1. Drawing Animation: Draws the @ logo outline in 2.2 seconds
    _drawController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    _drawAnimation = CurvedAnimation(
      parent: _drawController,
      curve: Curves.easeInOutCubic,
    );

    // 2. Pulse Animation: Logo scales up and glows once drawing completes
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _pulseScaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.0,
          end: 1.15,
        ).chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.15,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.bounceOut)),
        weight: 60,
      ),
    ]).animate(_pulseController);

    _pulseGlowAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 0.0,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 30,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.0,
          end: 0.2,
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 70,
      ),
    ]).animate(_pulseController);

    // 3. Text Reveal Animation: Starts fading in after logo is 60% drawn
    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _textOpacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _textController,
        curve: const Interval(0.0, 1.0, curve: Curves.easeOut),
      ),
    );

    _textSpacingAnimation = Tween<double>(begin: 4.0, end: 16.0).animate(
      CurvedAnimation(
        parent: _textController,
        curve: const Interval(0.0, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    // 4. Background Blob Motion Controller (slow infinite loop)
    _blobController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(reverse: true);

    // Listeners for triggers
    _drawController.addListener(() {
      if (_drawController.value >= 0.5 &&
          !_textController.isAnimating &&
          !_textController.isCompleted) {
        _textController.forward();
      }
    });

    _drawController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          _particlesActive = false; // stop generating new particles
        });
        // Trigger pulse/activation effect
        _pulseController.forward().then((_) {
          // Instead of navigating, loop the animation after a short delay
          Future.delayed(const Duration(milliseconds: 1500), () {
            if (mounted) {
              _drawController.reset();
              _pulseController.reset();
              _textController.reset();
              setState(() {
                _particlesActive = true;
              });
              _drawController.forward();
            }
          });
        });
      }
    });

    // Start drawing
    _drawController.forward();
  }

  @override
  void dispose() {
    _drawController.dispose();
    _pulseController.dispose();
    _textController.dispose();
    _blobController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    final primaryColor = const Color(0xFFD946EF); // Pink/Fuchsia
    final accentColor = const Color(0xFF06B6D4); // Cyan

    return Scaffold(
      backgroundColor: const Color(0xFF030712), // Deep rich black-blue
      body: AnimatedBuilder(
        animation: Listenable.merge([
          _blobController,
          _drawController,
          _pulseController,
          _textController,
        ]),
        builder: (context, child) {
          // Calculate floating coordinates for ambient blobs
          final blobValue = _blobController.value;
          final double blobX1 =
              size.width * 0.2 + (size.width * 0.15) * sin(blobValue * 2 * pi);
          final double blobY1 =
              size.height * 0.3 + (size.height * 0.1) * cos(blobValue * 2 * pi);

          final double blobX2 =
              size.width * 0.7 +
              (size.width * 0.15) * cos(blobValue * 2 * pi + pi);
          final double blobY2 =
              size.height * 0.6 +
              (size.height * 0.1) * sin(blobValue * 2 * pi + pi);

          return Stack(
            children: [
              // --- BACKGROUND AMBIENT BLOBS (Glassmorphism effect) ---
              Positioned(
                left: blobX1 - 150,
                top: blobY1 - 150,
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        primaryColor.withOpacity(0.12),
                        primaryColor.withOpacity(0.0),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: blobX2 - 170,
                top: blobY2 - 170,
                child: Container(
                  width: 340,
                  height: 340,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        accentColor.withOpacity(0.12),
                        accentColor.withOpacity(0.0),
                      ],
                    ),
                  ),
                ),
              ),

              // Subtlest center background glow that flashes with the pulse
              Center(
                child: Container(
                  width: 250,
                  height: 250,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        primaryColor.withOpacity(
                          0.08 + 0.15 * _pulseGlowAnimation.value,
                        ),
                        accentColor.withOpacity(
                          0.03 + 0.1 * _pulseGlowAnimation.value,
                        ),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),

              // --- LOGO PAINT & PARTICLE SYSTEM CONTAINER ---
              Center(
                child: ScaleTransition(
                  scale: _pulseScaleAnimation,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Particles layer
                      Positioned.fill(
                        child: ParticleEmitter(
                          tipPosition: _tipPosition,
                          isActive: _particlesActive,
                          primaryColor: primaryColor,
                          accentColor: accentColor,
                        ),
                      ),
                      // Glowing logo painter layer
                      SizedBox(
                        width: 220,
                        height: 220,
                        child: CustomPaint(
                          painter: LogoPainter(
                            progress: _drawAnimation.value,
                            primaryColor: primaryColor,
                            accentColor: accentColor,
                            onTipCalculated: (tip) {
                              if (mounted) {
                                setState(() {
                                  _tipPosition = tip;
                                });
                              }
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // --- BOTTOM TEXT DETAILS (Fades in dynamically) ---
              Positioned(
                bottom: 80,
                left: 0,
                right: 0,
                child: Opacity(
                  opacity: _textOpacityAnimation.value,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // App Name
                      Text(
                        '@ LOOP',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          letterSpacing: _textSpacingAnimation.value,
                          shadows: [
                            Shadow(
                              color: primaryColor.withOpacity(0.6),
                              offset: const Offset(0, 0),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Tagline
                      Text(
                        'Hello World Learners',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 3,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
