import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/smart_lock.dart';
import '../../theme/app_theme.dart';

/// Panel showing active smart locks and the option to create new ones.
class SmartLockPanel extends StatelessWidget {
  final List<SmartLock> locks;
  final int availableBalance;
  final VoidCallback onCreateLock;

  const SmartLockPanel({
    super.key,
    required this.locks,
    required this.availableBalance,
    required this.onCreateLock,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      decoration: AppTheme.glowCard(glowColor: const Color(0xFF7C4DFF)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF7C4DFF).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                ),
                child: const Icon(
                  Icons.lock_rounded,
                  color: Color(0xFF7C4DFF),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Smart Lock',
                      style: GoogleFonts.outfit(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.onSurface,
                      ),
                    ),
                    Text(
                      'Lock savings to earn rare badges',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: AppTheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: AppTheme.spacingMd),

          // Active locks
          if (locks.isNotEmpty) ...[
            ...locks.map((lock) => _SmartLockTile(lock: lock)),
            const SizedBox(height: AppTheme.spacingSm),
          ],

          // Badge showcase row
          if (locks.any((l) => l.isMatured)) ...[
            _buildBadgeShowcase(),
            const SizedBox(height: AppTheme.spacingSm),
          ],

          // Create lock CTA
          _buildCreateLockButton(),
        ],
      ),
    );
  }

  Widget _buildBadgeShowcase() {
    final maturedLocks = locks.where((l) => l.isMatured).toList();
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceElevated.withOpacity(0.5),
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
      ),
      child: Row(
        children: [
          Text(
            'Earned: ',
            style: GoogleFonts.inter(
              fontSize: 12,
              color: AppTheme.onSurfaceVariant,
            ),
          ),
          ...maturedLocks.map((l) => Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Text(l.badgeEmoji, style: const TextStyle(fontSize: 18)),
              )),
        ],
      ),
    );
  }

  Widget _buildCreateLockButton() {
    final canLock = availableBalance >= 500;
    return GestureDetector(
      onTap: canLock ? onCreateLock : null,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          gradient: canLock
              ? const LinearGradient(
                  colors: [Color(0xFF7C4DFF), Color(0xFF536DFE)],
                )
              : null,
          color: canLock ? null : AppTheme.surfaceElevated,
          borderRadius: BorderRadius.circular(AppTheme.radiusSm + 4),
          boxShadow: canLock
              ? [
                  BoxShadow(
                    color: const Color(0xFF7C4DFF).withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.lock_outline_rounded,
              size: 18,
              color: canLock ? Colors.white : AppTheme.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            Text(
              canLock ? 'Lock ₹500 for 30 days' : 'Need ₹500+ to lock',
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: canLock ? Colors.white : AppTheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A single smart lock tile with progress ring.
class _SmartLockTile extends StatelessWidget {
  final SmartLock lock;

  const _SmartLockTile({required this.lock});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingSm),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceElevated.withOpacity(0.5),
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        border: Border.all(
          color: lock.isMatured
              ? AppTheme.secondary.withOpacity(0.3)
              : const Color(0xFF7C4DFF).withOpacity(0.15),
        ),
      ),
      child: Row(
        children: [
          // Progress ring
          SizedBox(
            width: 44,
            height: 44,
            child: CustomPaint(
              painter: _ProgressRingPainter(
                progress: lock.progress,
                isMatured: lock.isMatured,
              ),
              child: Center(
                child: Text(
                  lock.isMatured ? '✓' : '${lock.daysRemaining}d',
                  style: GoogleFonts.inter(
                    fontSize: lock.isMatured ? 16 : 11,
                    fontWeight: FontWeight.w700,
                    color: lock.isMatured
                        ? AppTheme.secondary
                        : const Color(0xFF7C4DFF),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Lock info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '₹${lock.amount} locked',
                  style: GoogleFonts.outfit(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  lock.isMatured
                      ? 'Matured! Badge earned'
                      : '${lock.daysRemaining} days remaining',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: lock.isMatured
                        ? AppTheme.secondary
                        : AppTheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),

          // Badge preview
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: lock.isMatured
                  ? AppTheme.secondary.withOpacity(0.15)
                  : AppTheme.surfaceVariant,
              boxShadow: lock.isMatured
                  ? [
                      BoxShadow(
                        color: AppTheme.secondary.withOpacity(0.2),
                        blurRadius: 8,
                      ),
                    ]
                  : null,
            ),
            child: Text(
              lock.badgeEmoji,
              style: TextStyle(
                fontSize: 18,
                color: lock.isMatured ? null : Colors.white.withOpacity(0.3),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Circular progress ring for smart lock countdown.
class _ProgressRingPainter extends CustomPainter {
  final double progress;
  final bool isMatured;

  _ProgressRingPainter({
    required this.progress,
    required this.isMatured,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 3;

    // Background ring
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = AppTheme.surfaceElevated
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    // Progress arc
    final progressPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = isMatured ? AppTheme.secondary : const Color(0xFF7C4DFF);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      2 * pi * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(_ProgressRingPainter old) {
    return old.progress != progress || old.isMatured != isMatured;
  }
}
