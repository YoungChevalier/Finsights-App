import 'package:flutter/material.dart';
import '../models/leaderboard_entry.dart';
import 'leaderboard_provider.dart';

/// Mock implementation of [LeaderboardProvider] with hardcoded data.
class MockLeaderboardProvider implements LeaderboardProvider {
  static const _currentUserCollege = 'IIT Delhi';

  static const List<LeaderboardEntry> _allEntries = [
    LeaderboardEntry(
      rank: 1,
      username: 'Ananya S.',
      collegeName: 'IIT Delhi',
      weeklySavings: 2450,
      streakDays: 21,
      avatarLetter: 'A',
      avatarColor: Color(0xFFE040FB),
    ),
    LeaderboardEntry(
      rank: 2,
      username: 'Arjun K.',
      collegeName: 'IIT Delhi',
      weeklySavings: 2100,
      streakDays: 14,
      avatarLetter: 'A',
      avatarColor: Color(0xFF00E5FF),
      isCurrentUser: true,
    ),
    LeaderboardEntry(
      rank: 3,
      username: 'Priya M.',
      collegeName: 'IIT Bombay',
      weeklySavings: 1950,
      streakDays: 18,
      avatarLetter: 'P',
      avatarColor: Color(0xFF1DE9B6),
    ),
    LeaderboardEntry(
      rank: 4,
      username: 'Rahul V.',
      collegeName: 'IIT Delhi',
      weeklySavings: 1800,
      streakDays: 9,
      avatarLetter: 'R',
      avatarColor: Color(0xFFFF6D00),
    ),
    LeaderboardEntry(
      rank: 5,
      username: 'Sneha D.',
      collegeName: 'BITS Pilani',
      weeklySavings: 1650,
      streakDays: 12,
      avatarLetter: 'S',
      avatarColor: Color(0xFFFFD700),
    ),
    LeaderboardEntry(
      rank: 6,
      username: 'Vikram T.',
      collegeName: 'IIT Delhi',
      weeklySavings: 1500,
      streakDays: 7,
      avatarLetter: 'V',
      avatarColor: Color(0xFF6C63FF),
    ),
    LeaderboardEntry(
      rank: 7,
      username: 'Meera J.',
      collegeName: 'NIT Trichy',
      weeklySavings: 1420,
      streakDays: 15,
      avatarLetter: 'M',
      avatarColor: Color(0xFFFF5252),
    ),
    LeaderboardEntry(
      rank: 8,
      username: 'Karthik R.',
      collegeName: 'IIT Bombay',
      weeklySavings: 1300,
      streakDays: 5,
      avatarLetter: 'K',
      avatarColor: Color(0xFF00C853),
    ),
    LeaderboardEntry(
      rank: 9,
      username: 'Divya P.',
      collegeName: 'IIT Delhi',
      weeklySavings: 1180,
      streakDays: 10,
      avatarLetter: 'D',
      avatarColor: Color(0xFF448AFF),
    ),
    LeaderboardEntry(
      rank: 10,
      username: 'Aman G.',
      collegeName: 'BITS Pilani',
      weeklySavings: 1050,
      streakDays: 3,
      avatarLetter: 'A',
      avatarColor: Color(0xFFFF9100),
    ),
    LeaderboardEntry(
      rank: 11,
      username: 'Riya S.',
      collegeName: 'IIT Madras',
      weeklySavings: 980,
      streakDays: 8,
      avatarLetter: 'R',
      avatarColor: Color(0xFFEA80FC),
    ),
    LeaderboardEntry(
      rank: 12,
      username: 'Harsh M.',
      collegeName: 'IIT Delhi',
      weeklySavings: 850,
      streakDays: 4,
      avatarLetter: 'H',
      avatarColor: Color(0xFF80CBC4),
    ),
  ];

  @override
  Future<List<LeaderboardEntry>> getCollegeLeaderboard(String collegeName) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 300));
    final filtered = _allEntries
        .where((e) => e.collegeName == collegeName)
        .toList();
    // Re-rank within college
    return List.generate(filtered.length, (i) => LeaderboardEntry(
      rank: i + 1,
      username: filtered[i].username,
      collegeName: filtered[i].collegeName,
      weeklySavings: filtered[i].weeklySavings,
      streakDays: filtered[i].streakDays,
      avatarLetter: filtered[i].avatarLetter,
      avatarColor: filtered[i].avatarColor,
      isCurrentUser: filtered[i].isCurrentUser,
    ));
  }

  @override
  Future<List<LeaderboardEntry>> getAllCollegesLeaderboard() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _allEntries;
  }

  @override
  Future<int> getCurrentUserCollegeRank() async {
    final college = await getCollegeLeaderboard(_currentUserCollege);
    final user = college.indexWhere((e) => e.isCurrentUser);
    return user >= 0 ? user + 1 : -1;
  }

  @override
  Future<int> getCurrentUserGlobalRank() async {
    final user = _allEntries.indexWhere((e) => e.isCurrentUser);
    return user >= 0 ? user + 1 : -1;
  }
}
