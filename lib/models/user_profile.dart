/// Represents the current user's gamification profile.
class UserProfile {
  final String name;
  final int level;
  final String title;        // e.g. "Saver", "Investor"
  final int coinBalance;
  final String avatarEmoji;  // Emoji used as avatar placeholder
  final double xpProgress;   // 0.0 – 1.0 progress to next level

  const UserProfile({
    required this.name,
    required this.level,
    required this.title,
    required this.coinBalance,
    required this.avatarEmoji,
    required this.xpProgress,
  });
}
