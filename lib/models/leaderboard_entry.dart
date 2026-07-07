import 'package:flutter/material.dart';

/// A single user entry on the leaderboard.
class LeaderboardEntry {
  final int rank;
  final String username;
  final String collegeName;
  final int weeklySavings;
  final int streakDays;
  final String avatarLetter;
  final Color avatarColor;
  final bool isCurrentUser;

  const LeaderboardEntry({
    required this.rank,
    required this.username,
    required this.collegeName,
    required this.weeklySavings,
    required this.streakDays,
    required this.avatarLetter,
    required this.avatarColor,
    this.isCurrentUser = false,
  });
}
