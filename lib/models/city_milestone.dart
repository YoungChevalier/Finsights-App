import 'package:flutter/material.dart';

/// A city building milestone unlocked at a savings threshold.
class CityMilestone {
  final int index;
  final String name;
  final int threshold;       // Amount needed to unlock
  final IconData icon;
  final List<Color> gradientColors;
  final double buildingHeight; // Relative height (0.0 – 1.0)
  final double buildingWidth;  // Relative width (0.0 – 1.0)
  final String emoji;

  const CityMilestone({
    required this.index,
    required this.name,
    required this.threshold,
    required this.icon,
    required this.gradientColors,
    required this.buildingHeight,
    required this.buildingWidth,
    required this.emoji,
  });

  /// Whether this milestone is unlocked at the given balance.
  bool isUnlocked(int balance) => balance >= threshold;

  /// The 5 defined milestones.
  static const List<CityMilestone> all = [
    CityMilestone(
      index: 0,
      name: 'Chai Shop',
      threshold: 500,
      icon: Icons.local_cafe_rounded,
      gradientColors: [Color(0xFFFF8F00), Color(0xFF6D4C41)],
      buildingHeight: 0.30,
      buildingWidth: 0.55,
      emoji: '☕',
    ),
    CityMilestone(
      index: 1,
      name: 'Library',
      threshold: 2000,
      icon: Icons.menu_book_rounded,
      gradientColors: [Color(0xFF5C6BC0), Color(0xFF283593)],
      buildingHeight: 0.45,
      buildingWidth: 0.50,
      emoji: '📚',
    ),
    CityMilestone(
      index: 2,
      name: 'Bank',
      threshold: 5000,
      icon: Icons.account_balance_rounded,
      gradientColors: [Color(0xFFFFD700), Color(0xFF2E7D32)],
      buildingHeight: 0.58,
      buildingWidth: 0.52,
      emoji: '🏦',
    ),
    CityMilestone(
      index: 3,
      name: 'Hospital',
      threshold: 15000,
      icon: Icons.local_hospital_rounded,
      gradientColors: [Color(0xFFE0E0E0), Color(0xFF00897B)],
      buildingHeight: 0.50,
      buildingWidth: 0.60,
      emoji: '🏥',
    ),
    CityMilestone(
      index: 4,
      name: 'Skyscraper',
      threshold: 50000,
      icon: Icons.domain_rounded,
      gradientColors: [Color(0xFF00E5FF), Color(0xFF7C4DFF)],
      buildingHeight: 0.85,
      buildingWidth: 0.40,
      emoji: '🏙️',
    ),
  ];
}
