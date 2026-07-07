import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import 'animated_flame.dart';

/// Daily streak tracker with flame icon, progress indicators, and day markers.
class StreakTracker extends StatelessWidget {
  final int streakCount;
  final double weekProgress;
  final int todayWeekdayIndex; // 0 = Mon, 6 = Sun

  const StreakTracker({
    super.key,
    required this.streakCount,
    required this.weekProgress,
    required this.todayWeekdayIndex,
  });

  static const _dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      decoration: AppTheme.glowCard(glowColor: AppTheme.streakOrange),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            children: [
              const AnimatedFlame(size: 30),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '$streakCount-day streak',
                          style: GoogleFonts.outfit(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.onSurface,
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (streakCount >= 7)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              gradient: AppTheme.streakGradient,
                              borderRadius:
                                  BorderRadius.circular(AppTheme.radiusXl),
                            ),
                            child: Text(
                              '🔥 ON FIRE',
                              style: GoogleFonts.inter(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _motivationalText(),
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: AppTheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: AppTheme.spacingMd),

          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 8,
              child: LinearProgressIndicator(
                value: weekProgress,
                backgroundColor: AppTheme.surfaceElevated,
                valueColor:
                    const AlwaysStoppedAnimation<Color>(AppTheme.streakOrange),
              ),
            ),
          ),

          const SizedBox(height: AppTheme.spacingMd),

          // Day-of-week indicators
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (index) => _buildDayIndicator(index)),
          ),
        ],
      ),
    );
  }

  Widget _buildDayIndicator(int index) {
    // Calculate which days in the week have been completed
    // The streak covers today and the N-1 days before it
    final daysCompletedThisWeek = (streakCount % 7 == 0 ? 7 : streakCount % 7);
    final startDay = todayWeekdayIndex - daysCompletedThisWeek + 1;
    final isCompleted = index >= startDay && index <= todayWeekdayIndex;
    final isToday = index == todayWeekdayIndex;

    return Column(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isCompleted
                ? AppTheme.streakOrange.withOpacity(isToday ? 1.0 : 0.6)
                : AppTheme.surfaceElevated,
            border: isToday
                ? Border.all(color: AppTheme.streakOrange, width: 2)
                : null,
            boxShadow: isToday
                ? [
                    BoxShadow(
                      color: AppTheme.streakOrange.withOpacity(0.4),
                      blurRadius: 8,
                      spreadRadius: 1,
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: isCompleted
                ? const Icon(Icons.check_rounded, size: 18, color: Colors.white)
                : Text(
                    _dayLabels[index],
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.onSurfaceVariant,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _dayLabels[index],
          style: GoogleFonts.inter(
            fontSize: 10,
            fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
            color: isToday ? AppTheme.streakOrange : AppTheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  String _motivationalText() {
    if (streakCount >= 30) return 'Legendary! You\'re unstoppable 🏆';
    if (streakCount >= 14) return 'Two weeks strong! Keep going 💪';
    if (streakCount >= 7) return 'One full week! Amazing! 🎯';
    if (streakCount >= 3) return 'Building momentum! Don\'t break it 🚀';
    return 'Keep it up! Consistency is key ✨';
  }
}
