import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

class Particle {
  Offset position;
  Offset velocity;
  final Color color;
  final double maxLife;
  double life;
  double size;

  Particle({
    required this.position,
    required this.velocity,
    required this.color,
    required this.maxLife,
    required this.life,
    required this.size,
  });

  bool update(double delta) {
    life -= delta;
    position += velocity * delta;
    // Add slight resistance/drift
    velocity = Offset(velocity.dx * 0.98, velocity.dy * 0.98 - 8 * delta); // float up slightly
    return life > 0;
  }
}

class ParticleEmitter extends StatefulWidget {
  final Offset tipPosition;
  final bool isActive;
  final Color primaryColor;
  final Color accentColor;

  const ParticleEmitter({
    super.key,
    required this.tipPosition,
    required this.isActive,
    required this.primaryColor,
    required this.accentColor,
  });

  @override
  State<ParticleEmitter> createState() => _ParticleEmitterState();
}

class _ParticleEmitterState extends State<ParticleEmitter> with SingleTickerProviderStateMixin {
  late Ticker _ticker;
  final List<Particle> _particles = [];
  final Random _random = Random();
  Duration _lastElapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant ParticleEmitter oldWidget) {
    super.didUpdateWidget(oldWidget);
    // If the tip position changed and we are active, spawn particles
    if (widget.isActive && oldWidget.tipPosition != widget.tipPosition && widget.tipPosition != Offset.zero) {
      _spawnParticles(widget.tipPosition, count: 3);
    }
  }

  void _spawnParticles(Offset position, {int count = 2}) {
    for (int i = 0; i < count; i++) {
      // Random angle and speed
      final double angle = _random.nextDouble() * 2 * pi;
      final double speed = 30 + _random.nextDouble() * 60; // pixels per second
      final Offset velocity = Offset(cos(angle) * speed, sin(angle) * speed);

      // Interpolate between primary and accent colors
      final Color color = Color.lerp(
        widget.primaryColor,
        widget.accentColor,
        _random.nextDouble(),
      )!.withOpacity(0.8 + _random.nextDouble() * 0.2);

      _particles.add(
        Particle(
          position: position,
          velocity: velocity,
          color: color,
          maxLife: 0.6 + _random.nextDouble() * 0.6, // 0.6 to 1.2 seconds life
          life: 0.6 + _random.nextDouble() * 0.6,
          size: 2.0 + _random.nextDouble() * 5.0,
        ),
      );
    }
  }

  void _onTick(Duration elapsed) {
    if (_lastElapsed == Duration.zero) {
      _lastElapsed = elapsed;
      return;
    }

    final double delta = (elapsed.inMicroseconds - _lastElapsed.inMicroseconds) / 1000000.0;
    _lastElapsed = elapsed;

    if (!mounted) return;

    setState(() {
      _particles.removeWhere((particle) => !particle.update(delta));
    });
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: ParticlePainter(particles: _particles),
      size: Size.infinite,
    );
  }
}

class ParticlePainter extends CustomPainter {
  final List<Particle> particles;

  ParticlePainter({required this.particles});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..style = PaintingStyle.fill;

    for (final particle in particles) {
      final double opacity = max(0.0, min(1.0, particle.life / particle.maxLife));
      paint.color = particle.color.withOpacity(opacity);

      // Create a nice glow around each particle
      final double currentSize = particle.size * (0.3 + 0.7 * opacity);
      
      // Draw outer soft glow
      paint.maskFilter = MaskFilter.blur(BlurStyle.normal, currentSize * 0.8);
      canvas.drawCircle(particle.position, currentSize * 1.8, paint);

      // Draw inner bright core
      paint.maskFilter = null;
      paint.color = Colors.white.withOpacity(opacity);
      canvas.drawCircle(particle.position, currentSize * 0.7, paint);
    }
  }

  @override
  bool shouldRepaint(covariant ParticlePainter oldDelegate) {
    return true; // Particles update positions every tick, so we must repaint
  }
}
