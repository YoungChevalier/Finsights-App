import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/city_milestone.dart';
import '../../theme/app_theme.dart';

/// Full-screen celebration overlay shown when a new building is unlocked.
class BuildingUnlockOverlay extends StatefulWidget {
  final CityMilestone milestone;
  final VoidCallback onDismiss;

  const BuildingUnlockOverlay({
    super.key,
    required this.milestone,
    required this.onDismiss,
  });

  @override
  State<BuildingUnlockOverlay> createState() => _BuildingUnlockOverlayState();
}

class _BuildingUnlockOverlayState extends State<BuildingUnlockOverlay>
    with TickerProviderStateMixin {
  late final AnimationController _mainController;
  late final AnimationController _particleController;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _fadeAnim;
  late final Animation<double> _textSlide;

  final List<_Particle> _particles = [];
  final _random = Random();

  @override
  void initState() {
    super.initState();

    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );

    _scaleAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.3), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 1.3, end: 0.9), weight: 15),
      TweenSequenceItem(tween: Tween(begin: 0.9, end: 1.0), weight: 15),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 40),
    ]).animate(CurvedAnimation(
      parent: _mainController,
      curve: Curves.easeOut,
    ));

    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.2, curve: Curves.easeIn),
      ),
    );

    _textSlide = Tween<double>(begin: 30.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.2, 0.5, curve: Curves.easeOutCubic),
      ),
    );

    // Particle controller
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    // Generate celebration particles
    for (int i = 0; i < 30; i++) {
      _particles.add(_Particle(
        angle: _random.nextDouble() * 2 * pi,
        speed: 50 + _random.nextDouble() * 150,
        size: 3 + _random.nextDouble() * 5,
        color: [
          widget.milestone.gradientColors[0],
          widget.milestone.gradientColors[1],
          AppTheme.tertiary,
          AppTheme.primary,
          AppTheme.secondary,
        ][_random.nextInt(5)],
      ));
    }

    _mainController.forward();
    _particleController.forward();

    // Auto-dismiss
    Future.delayed(const Duration(milliseconds: 2800), () {
      if (mounted) widget.onDismiss();
    });
  }

  @override
  void dispose() {
    _mainController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_mainController, _particleController]),
      builder: (context, child) {
        return GestureDetector(
          onTap: widget.onDismiss,
          child: Container(
            color: Colors.black.withOpacity(0.7 * _fadeAnim.value),
            child: Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Particles
                  ..._particles.map((p) {
                    final progress = _particleController.value;
                    final dx = cos(p.angle) * p.speed * progress;
                    final dy = sin(p.angle) * p.speed * progress - 30;
                    final opacity = (1.0 - progress).clamp(0.0, 1.0);
                    return Positioned(
                      left: MediaQuery.of(context).size.width / 2 + dx,
                      top: MediaQuery.of(context).size.height / 2 + dy,
                      child: Opacity(
                        opacity: opacity,
                        child: Container(
                          width: p.size,
                          height: p.size,
                          decoration: BoxDecoration(
                            color: p.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    );
                  }),
                  // Main content
                  Transform.scale(
                    scale: _scaleAnim.value,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Building icon
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: widget.milestone.gradientColors,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: widget.milestone.gradientColors[0]
                                    .withOpacity(0.5),
                                blurRadius: 30,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: Icon(
                            widget.milestone.icon,
                            size: 36,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Unlock text
                        Transform.translate(
                          offset: Offset(0, _textSlide.value),
                          child: Opacity(
                            opacity: _fadeAnim.value,
                            child: Column(
                              children: [
                                Text(
                                  '🎉 New Building Unlocked!',
                                  style: GoogleFonts.outfit(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '${widget.milestone.emoji} ${widget.milestone.name}',
                                  style: GoogleFonts.outfit(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w800,
                                    foreground: Paint()
                                      ..shader = LinearGradient(
                                        colors:
                                            widget.milestone.gradientColors,
                                      ).createShader(
                                        const Rect.fromLTWH(0, 0, 250, 40),
                                      ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Milestone: ₹${_formatAmount(widget.milestone.threshold)}',
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    color: AppTheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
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
      },
    );
  }

  String _formatAmount(int amount) {
    if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(amount % 1000 == 0 ? 0 : 1)}k';
    }
    return amount.toString();
  }
}

class _Particle {
  final double angle;
  final double speed;
  final double size;
  final Color color;

  _Particle({
    required this.angle,
    required this.speed,
    required this.size,
    required this.color,
  });
}
