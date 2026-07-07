import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/city_milestone.dart';
import '../../theme/app_theme.dart';
import 'isometric_building.dart';

/// The full isometric city visualization with sky, ground, and buildings.
class IsometricCity extends StatefulWidget {
  final int balance;
  final int? justUnlockedIndex; // index of building that was just unlocked

  const IsometricCity({
    super.key,
    required this.balance,
    this.justUnlockedIndex,
  });

  @override
  State<IsometricCity> createState() => _IsometricCityState();
}

class _IsometricCityState extends State<IsometricCity>
    with SingleTickerProviderStateMixin {
  late final AnimationController _skyController;

  @override
  void initState() {
    super.initState();
    _skyController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _skyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 320,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(
          color: AppTheme.primary.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        child: Stack(
          children: [
            // Night sky gradient
            _buildSky(),
            // Animated stars
            _buildStars(),
            // Moon
            _buildMoon(),
            // Ground plane
            _buildGround(),
            // Buildings
            _buildBuildings(),
            // City name label
            _buildCityLabel(),
          ],
        ),
      ),
    );
  }

  Widget _buildSky() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF0D0B2E),
            Color(0xFF1A1145),
            Color(0xFF0F1B3D),
            Color(0xFF0A0E21),
          ],
          stops: [0.0, 0.3, 0.7, 1.0],
        ),
      ),
    );
  }

  Widget _buildStars() {
    return AnimatedBuilder(
      animation: _skyController,
      builder: (context, child) {
        return CustomPaint(
          size: Size.infinite,
          painter: _StarsPainter(
            twinklePhase: _skyController.value,
          ),
        );
      },
    );
  }

  Widget _buildMoon() {
    return Positioned(
      top: 20,
      right: 30,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFFFFF9C4),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFFF9C4).withOpacity(0.3),
              blurRadius: 20,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              top: 3,
              left: 5,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF0D0B2E).withOpacity(0.3),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGround() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      height: 60,
      child: CustomPaint(
        painter: _GroundPainter(),
      ),
    );
  }

  Widget _buildBuildings() {
    final milestones = CityMilestone.all;
    return Positioned(
      bottom: 40,
      left: 0,
      right: 0,
      top: 60,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(milestones.length, (i) {
          final m = milestones[i];
          final unlocked = m.isUnlocked(widget.balance);
          final justUnlocked = widget.justUnlockedIndex == i;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              IsometricBuilding(
                milestone: m,
                isUnlocked: unlocked,
                animateUnlock: justUnlocked,
              ),
              const SizedBox(height: 4),
              Text(
                m.emoji,
                style: TextStyle(
                  fontSize: 14,
                  color: unlocked
                      ? Colors.white
                      : Colors.white.withOpacity(0.3),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildCityLabel() {
    final unlockedCount = CityMilestone.all
        .where((m) => m.isUnlocked(widget.balance))
        .length;
    return Positioned(
      top: 12,
      left: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'My Future City',
            style: GoogleFonts.outfit(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Colors.white.withOpacity(0.7),
            ),
          ),
          Text(
            '$unlockedCount / ${CityMilestone.all.length} buildings',
            style: GoogleFonts.inter(
              fontSize: 10,
              color: Colors.white.withOpacity(0.4),
            ),
          ),
        ],
      ),
    );
  }
}

/// Paints twinkling stars in the night sky.
class _StarsPainter extends CustomPainter {
  final double twinklePhase;
  _StarsPainter({required this.twinklePhase});

  @override
  void paint(Canvas canvas, Size size) {
    final random = Random(123); // deterministic
    final starPaint = Paint();

    for (int i = 0; i < 40; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height * 0.65;
      final baseRadius = 0.5 + random.nextDouble() * 1.5;
      final phase = (twinklePhase + random.nextDouble()) % 1.0;
      final twinkle = 0.3 + 0.7 * ((sin(phase * 2 * pi) + 1) / 2);

      starPaint.color = Colors.white.withOpacity(twinkle * 0.8);
      canvas.drawCircle(Offset(x, y), baseRadius * twinkle, starPaint);
    }
  }

  @override
  bool shouldRepaint(_StarsPainter oldDelegate) {
    return oldDelegate.twinklePhase != twinklePhase;
  }
}

/// Paints the isometric ground plane.
class _GroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Ground gradient
    final groundPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF1A2744), Color(0xFF0F1B2E)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), groundPaint);

    // Grid lines
    final gridPaint = Paint()
      ..color = const Color(0xFF2A3A5C).withOpacity(0.3)
      ..strokeWidth = 0.5;

    for (double x = 0; x < size.width; x += 20) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + size.height * 0.5, size.height),
        gridPaint,
      );
      canvas.drawLine(
        Offset(x, 0),
        Offset(x - size.height * 0.5, size.height),
        gridPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
