import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../models/lesson_card.dart';
import '../models/friend_activity.dart';

/// Hardcoded mock data for development.
class MockData {
  MockData._();

  static const UserProfile currentUser = UserProfile(
    name: 'Arjun',
    level: 7,
    title: 'Saver',
    coinBalance: 2340,
    avatarEmoji: '🧑‍💼',
    xpProgress: 0.65,
  );

  static const List<LessonCard> lessons = [
    LessonCard(
      title: 'Budgeting 101',
      subtitle: 'Master the 50/30/20 rule',
      icon: Icons.account_balance_wallet_rounded,
      gradientColors: [Color(0xFF6C63FF), Color(0xFF3F3D9E)],
      duration: '3 min',
    ),
    LessonCard(
      title: 'SIP vs FD',
      subtitle: 'Where to park your money',
      icon: Icons.trending_up_rounded,
      gradientColors: [Color(0xFF00E5FF), Color(0xFF0091EA)],
      duration: '5 min',
    ),
    LessonCard(
      title: 'Emergency Fund',
      subtitle: 'Build your safety net',
      icon: Icons.shield_rounded,
      gradientColors: [Color(0xFF1DE9B6), Color(0xFF00897B)],
      duration: '4 min',
    ),
    LessonCard(
      title: 'Tax Saving',
      subtitle: 'Section 80C decoded',
      icon: Icons.receipt_long_rounded,
      gradientColors: [Color(0xFFFF6D00), Color(0xFFE65100)],
      duration: '6 min',
    ),
    LessonCard(
      title: 'Credit Score',
      subtitle: 'Why 750+ matters',
      icon: Icons.credit_score_rounded,
      gradientColors: [Color(0xFFE040FB), Color(0xFF7B1FA2)],
      duration: '3 min',
    ),
  ];

  static const List<FriendActivity> friendActivities = [
    FriendActivity(
      name: 'Alex',
      action: 'just saved ₹50',
      timeAgo: '2m ago',
      avatarColor: Color(0xFF00E5FF),
      avatarLetter: 'A',
    ),
    FriendActivity(
      name: 'Priya',
      action: 'completed "Budgeting 101"',
      timeAgo: '5m ago',
      avatarColor: Color(0xFF1DE9B6),
      avatarLetter: 'P',
    ),
    FriendActivity(
      name: 'Rahul',
      action: 'earned 🔥 7-day streak',
      timeAgo: '12m ago',
      avatarColor: Color(0xFFFF6D00),
      avatarLetter: 'R',
    ),
    FriendActivity(
      name: 'Sneha',
      action: 'invested ₹500 in SIP',
      timeAgo: '18m ago',
      avatarColor: Color(0xFFE040FB),
      avatarLetter: 'S',
    ),
    FriendActivity(
      name: 'Vikram',
      action: 'unlocked "Investor" title',
      timeAgo: '25m ago',
      avatarColor: Color(0xFFFFD700),
      avatarLetter: 'V',
    ),
    FriendActivity(
      name: 'Meera',
      action: 'just saved ₹200',
      timeAgo: '32m ago',
      avatarColor: Color(0xFF6C63FF),
      avatarLetter: 'M',
    ),
  ];
}
