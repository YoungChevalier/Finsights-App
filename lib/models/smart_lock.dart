/// A savings lock that earns the user a cosmetic badge upon maturity.
class SmartLock {
  final String id;
  final int amount;
  final DateTime lockDate;
  final DateTime unlockDate;
  final String badgeName;
  final String badgeEmoji;

  const SmartLock({
    required this.id,
    required this.amount,
    required this.lockDate,
    required this.unlockDate,
    required this.badgeName,
    required this.badgeEmoji,
  });

  /// Whether the lock period has completed.
  bool get isMatured => DateTime.now().isAfter(unlockDate);

  /// Total duration of the lock in days.
  int get totalDays => unlockDate.difference(lockDate).inDays;

  /// Days elapsed since lock was created.
  int get daysElapsed {
    final elapsed = DateTime.now().difference(lockDate).inDays;
    return elapsed.clamp(0, totalDays);
  }

  /// Days remaining until unlock.
  int get daysRemaining => (totalDays - daysElapsed).clamp(0, totalDays);

  /// Progress as fraction (0.0 – 1.0).
  double get progress => totalDays > 0 ? daysElapsed / totalDays : 1.0;

  /// Available badge tiers based on locked amount.
  static const List<Map<String, String>> badgeTiers = [
    {'name': 'Diamond Saver', 'emoji': '🛡️'},
    {'name': 'Gold Vault', 'emoji': '🏆'},
    {'name': 'Platinum Shield', 'emoji': '💎'},
    {'name': 'Star Keeper', 'emoji': '🌟'},
    {'name': 'Crown Holder', 'emoji': '👑'},
  ];

  /// Pick a badge based on amount.
  static Map<String, String> badgeForAmount(int amount) {
    if (amount >= 10000) return badgeTiers[4];
    if (amount >= 5000) return badgeTiers[3];
    if (amount >= 2000) return badgeTiers[2];
    if (amount >= 1000) return badgeTiers[1];
    return badgeTiers[0];
  }
}
