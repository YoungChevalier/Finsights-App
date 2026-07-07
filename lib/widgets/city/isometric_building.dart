import 'dart:math';
import 'package:flutter/material.dart';
import '../../models/city_milestone.dart';
import '../../theme/app_theme.dart';

/// An individual isometric building rendered with CustomPainter.
///
/// When [isUnlocked] is true, the building is fully colored with
/// glowing windows. When locked, it renders as a dim silhouette.
class IsometricBuilding extends StatefulWidget {
  final CityMilestone milestone;
  final bool isUnlocked;
  final bool animateUnlock; // triggers the bounce-in

  const IsometricBuilding({
    super.key,
    required this.milestone,
    required this.isUnlocked,
    this.animateUnlock = false,
  });

  @override
  State<IsometricBuilding> createState() => _IsometricBuildingState();
}

class _IsometricBuildingState extends State<IsometricBuilding>
    with TickerProviderStateMixin {
  late final AnimationController _unlockController;
  late final Animation<double> _unlockScale;
  late final AnimationController _idleController;
  late final Animation<double> _idleBreath;

  @override
  void initState() {
    super.initState();

    // Unlock bounce animation
    _unlockController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _unlockScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _unlockController, curve: Curves.elasticOut),
    );

    // Idle breathing for unlocked buildings
    _idleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );
    _idleBreath = Tween<double>(begin: 0.98, end: 1.02).animate(
      CurvedAnimation(parent: _idleController, curve: Curves.easeInOut),
    );

    if (widget.isUnlocked && !widget.animateUnlock) {
      _unlockController.value = 1.0;
      _idleController.repeat(reverse: true);
    }
    if (widget.animateUnlock) {
      _unlockController.forward().then((_) {
        if (mounted) _idleController.repeat(reverse: true);
      });
    }
  }

  @override
  void didUpdateWidget(IsometricBuilding oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isUnlocked && widget.isUnlocked) {
      _unlockController.forward(from: 0.0).then((_) {
        if (mounted) _idleController.repeat(reverse: true);
      });
    }
  }

  @override
  void dispose() {
    _unlockController.dispose();
    _idleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_unlockController, _idleController]),
      builder: (context, child) {
        final scale = widget.isUnlocked
            ? _unlockScale.value * _idleBreath.value
            : 1.0;

        return Transform.scale(
          scale: scale,
          alignment: Alignment.bottomCenter,
          child: CustomPaint(
            size: const Size(80, 140),
            painter: _BuildingPainter(
              milestone: widget.milestone,
              isUnlocked: widget.isUnlocked && _unlockController.value > 0.3,
              animProgress: _unlockController.value,
            ),
          ),
        );
      },
    );
  }
}

/// CustomPainter that draws an isometric 3-face building.
class _BuildingPainter extends CustomPainter {
  final CityMilestone milestone;
  final bool isUnlocked;
  final double animProgress;

  _BuildingPainter({
    required this.milestone,
    required this.isUnlocked,
    required this.animProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final bw = size.width * milestone.buildingWidth;
    final bh = size.height * milestone.buildingHeight;
    final cx = size.width / 2;
    final baseY = size.height * 0.92;

    // Isometric angle
    const isoAngle = 0.46; // ~26 degrees

    final halfW = bw / 2;
    final depth = halfW * 0.5;

    // ── Building faces ────────────────────────────────────
    final Color leftColor;
    final Color rightColor;
    final Color topColor;

    if (isUnlocked) {
      leftColor = milestone.gradientColors[0];
      rightColor = milestone.gradientColors[1];
      topColor = Color.lerp(
        milestone.gradientColors[0],
        Colors.white,
        0.3,
      )!;
    } else {
      leftColor = const Color(0xFF1A1F36);
      rightColor = const Color(0xFF12162A);
      topColor = const Color(0xFF222844);
    }

    // Left face
    final leftPath = Path()
      ..moveTo(cx - halfW, baseY)
      ..lineTo(cx - halfW, baseY - bh)
      ..lineTo(cx, baseY - bh - depth * isoAngle)
      ..lineTo(cx, baseY - depth * isoAngle)
      ..close();

    final leftPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [leftColor, leftColor.withOpacity(0.7)],
      ).createShader(Rect.fromLTWH(cx - halfW, baseY - bh, halfW, bh));

    canvas.drawPath(leftPath, leftPaint);

    // Right face
    final rightPath = Path()
      ..moveTo(cx, baseY - depth * isoAngle)
      ..lineTo(cx, baseY - bh - depth * isoAngle)
      ..lineTo(cx + halfW, baseY - bh)
      ..lineTo(cx + halfW, baseY)
      ..close();

    final rightPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [rightColor, rightColor.withOpacity(0.6)],
      ).createShader(Rect.fromLTWH(cx, baseY - bh, halfW, bh));

    canvas.drawPath(rightPath, rightPaint);

    // Top face
    final topPath = Path()
      ..moveTo(cx - halfW, baseY - bh)
      ..lineTo(cx, baseY - bh - depth * isoAngle)
      ..lineTo(cx + halfW, baseY - bh)
      ..lineTo(cx, baseY - bh + depth * isoAngle)
      ..close();

    canvas.drawPath(topPath, Paint()..color = topColor);

    // ── Outline ───────────────────────────────────────────
    final outlinePaint = Paint()
      ..color = (isUnlocked
              ? milestone.gradientColors[0]
              : const Color(0xFF2A2F4A))
          .withOpacity(0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.drawPath(leftPath, outlinePaint);
    canvas.drawPath(rightPath, outlinePaint);
    canvas.drawPath(topPath, outlinePaint);

    // ── Windows (only when unlocked) ──────────────────────
    if (isUnlocked) {
      _drawWindows(canvas, cx, baseY, halfW, bh, depth, isoAngle);
    }

    // ── Lock icon (when locked) ───────────────────────────
    if (!isUnlocked) {
      _drawLockIcon(canvas, cx, baseY, bh);
    }

    // ── Glow effect (unlocked) ────────────────────────────
    if (isUnlocked) {
      final glowPaint = Paint()
        ..color = milestone.gradientColors[0].withOpacity(0.08 * animProgress)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16);
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(cx, baseY - bh / 2),
          width: bw + 20,
          height: bh + 20,
        ),
        glowPaint,
      );
    }
  }

  void _drawWindows(Canvas canvas, double cx, double baseY, double halfW,
      double bh, double depth, double isoAngle) {
    final windowPaint = Paint()..color = const Color(0xFFFFE082).withOpacity(0.8);
    final windowOff = Paint()..color = const Color(0xFF1A237E).withOpacity(0.6);
    final random = Random(milestone.index * 42); // deterministic

    const rows = 4;
    const cols = 2;
    final ww = halfW * 0.22;
    final wh = bh * 0.08;
    final paddingX = halfW * 0.15;
    final paddingY = bh * 0.08;
    final spacingX = (halfW - 2 * paddingX - cols * ww) / (cols - 1).clamp(1, 10);
    final spacingY = (bh * 0.7 - rows * wh) / (rows - 1).clamp(1, 10);

    // Left face windows
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        final x = cx - halfW + paddingX + c * (ww + spacingX);
        final y = baseY - bh + paddingY + r * (wh + spacingY);
        final isLit = random.nextBool();
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y, ww, wh),
            const Radius.circular(1),
          ),
          isLit ? windowPaint : windowOff,
        );
        if (isLit) {
          // Window glow
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(x - 1, y - 1, ww + 2, wh + 2),
              const Radius.circular(2),
            ),
            Paint()
              ..color = const Color(0xFFFFE082).withOpacity(0.15)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
          );
        }
      }
    }

    // Right face windows
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        final x = cx + paddingX * 0.5 + c * (ww + spacingX);
        final y = baseY - bh + paddingY + r * (wh + spacingY);
        final isLit = random.nextBool();
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y, ww, wh),
            const Radius.circular(1),
          ),
          isLit ? windowPaint : windowOff,
        );
      }
    }
  }

  void _drawLockIcon(Canvas canvas, double cx, double baseY, double bh) {
    final iconCenter = Offset(cx, baseY - bh / 2);
    // Lock body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: iconCenter, width: 14, height: 12),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFF9E9E9E).withOpacity(0.6),
    );
    // Lock shackle
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(iconCenter.dx, iconCenter.dy - 8),
        width: 10,
        height: 12,
      ),
      pi,
      pi,
      false,
      Paint()
        ..color = const Color(0xFF9E9E9E).withOpacity(0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
  }

  @override
  bool shouldRepaint(_BuildingPainter oldDelegate) {
    return oldDelegate.isUnlocked != isUnlocked ||
        oldDelegate.animProgress != animProgress;
  }
}
