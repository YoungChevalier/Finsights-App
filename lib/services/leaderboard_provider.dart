import '../models/leaderboard_entry.dart';

/// Abstract interface for leaderboard data.
///
/// Swap [MockLeaderboardProvider] for a real API implementation
/// without touching any UI code.
abstract class LeaderboardProvider {
  /// Get ranked leaderboard entries for a specific college.
  Future<List<LeaderboardEntry>> getCollegeLeaderboard(String collegeName);

  /// Get ranked leaderboard entries across all colleges.
  Future<List<LeaderboardEntry>> getAllCollegesLeaderboard();

  /// Get the current user's rank within their college.
  Future<int> getCurrentUserCollegeRank();

  /// Get the current user's rank globally.
  Future<int> getCurrentUserGlobalRank();
}
