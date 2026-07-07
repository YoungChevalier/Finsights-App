import 'dart:math';
import 'package:flutter/material.dart';

/// An animated flame icon with pulsing glow and ember particles.
class AnimatedFlame extends StatefulWidget {
  final double size;

  const AnimatedFlame({super.key, this.size = 32});

  @override
  State<AnimatedFlame> createState() => _AnimatedFlameState();
}

class _AnimatedFlameState extends State<AnimatedFlame>
    with TickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final AnimationController _particleController;
  late final Animation<double> _scale;
  late final Animation<double> _glowOpacity;

  final List<_EmberParticle> _embers = [];
  final _random = Random();

  @override
  void initState() {
    super.initState();

    // Pulse animation for the flame
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _scale = Tween<double>(begin: 0.9, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _glowOpacity = Tween<double>(begin: 0.3, end: 0.7).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Particle drift animation
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    // Generate ember particles
    for (int i = 0; i < 5; i++) {
      _embers.add(_EmberParticle(
        offsetX: (_random.nextDouble() - 0.5) * 20,
        startDelay: _random.nextDouble(),
        size: 2 + _random.nextDouble() * 3,
      ));
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_pulseController, _particleController]),
      builder: (context, child) {
        return SizedBox(
          width: widget.size * 1.5,
          height: widget.size * 1.8,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              // Glow backdrop
              Positioned(
                bottom: 0,
                child: Container(
                  width: widget.size * 1.2,
                  height: widget.size * 1.2,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFF6D00)
                            .withOpacity(_glowOpacity.value),
                        blurRadius: 20,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
              // Ember particles
              ..._embers.map((ember) {
                final progress =
                    ((_particleController.value + ember.startDelay) % 1.0);
                final y = -progress * widget.size * 1.2;
                final opacity = (1.0 - progress).clamp(0.0, 1.0);
                return Positioned(
                  bottom: widget.size * 0.3 - y,
                  left: widget.size * 0.75 + ember.offsetX,
                  child: Opacity(
                    opacity: opacity * 0.7,
                    child: Container(
                      width: ember.size,
                      height: ember.size,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color.lerp(
                          const Color(0xFFFFD700),
                          const Color(0xFFFF6D00),
                          progress,
                        ),
                      ),
                    ),
                  ),
                );
              }),
              // Main flame icon
              Transform.scale(
                scale: _scale.value,
                child: ShaderMask(
                  shaderCallback: (bounds) {
                    return const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFFFFD700),
                        Color(0xFFFF6D00),
                        Color(0xFFFF1744),
                      ],
                    ).createShader(bounds);
                  },
                  child: Icon(
                    Icons.local_fire_department_rounded,
                    size: widget.size,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _EmberParticle {
  final double offsetX;
  final double startDelay;
  final double size;

  _EmberParticle({
    required this.offsetX,
    required this.startDelay,
    required this.size,
  });
}
