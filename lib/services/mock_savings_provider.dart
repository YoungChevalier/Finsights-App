import 'package:shared_preferences/shared_preferences.dart';
import '../models/smart_lock.dart';
import 'savings_provider.dart';

/// Mock implementation of [SavingsProvider] using local state.
///
/// Persists balance and smart locks via SharedPreferences.
/// Replace with a real API provider for production.
class MockSavingsProvider implements SavingsProvider {
  static const String _keyBalance = 'city_savings_balance';
  static const String _keyLockCount = 'smart_lock_count';
  static const String _keyLockPrefix = 'smart_lock_';

  int _cachedBalance = -1;
  List<SmartLock>? _cachedLocks;

  @override
  Future<int> getBalance() async {
    if (_cachedBalance >= 0) return _cachedBalance;
    final prefs = await SharedPreferences.getInstance();
    _cachedBalance = prefs.getInt(_keyBalance) ?? 750; // Start with ₹750
    return _cachedBalance;
  }

  @override
  Future<int> addFunds(int amount) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await getBalance();
    final newBalance = current + amount;
    await prefs.setInt(_keyBalance, newBalance);
    _cachedBalance = newBalance;
    return newBalance;
  }

  @override
  Future<List<SmartLock>> getSmartLocks() async {
    if (_cachedLocks != null) return _cachedLocks!;
    final prefs = await SharedPreferences.getInstance();
    final count = prefs.getInt(_keyLockCount) ?? 0;
    final locks = <SmartLock>[];

    for (int i = 0; i < count; i++) {
      final data = prefs.getString('$_keyLockPrefix$i');
      if (data != null) {
        final parts = data.split('|');
        if (parts.length == 6) {
          locks.add(SmartLock(
            id: parts[0],
            amount: int.parse(parts[1]),
            lockDate: DateTime.parse(parts[2]),
            unlockDate: DateTime.parse(parts[3]),
            badgeName: parts[4],
            badgeEmoji: parts[5],
          ));
        }
      }
    }

    _cachedLocks = locks;
    return locks;
  }

  @override
  Future<SmartLock> createSmartLock(int amount, int durationDays) async {
    final prefs = await SharedPreferences.getInstance();

    // Deduct from balance
    final current = await getBalance();
    if (current < amount) {
      throw Exception('Insufficient balance: ₹$current < ₹$amount');
    }
    await prefs.setInt(_keyBalance, current - amount);
    _cachedBalance = current - amount;

    // Create the lock
    final now = DateTime.now();
    final badge = SmartLock.badgeForAmount(amount);
    final locks = await getSmartLocks();
    final lock = SmartLock(
      id: 'lock_${locks.length}',
      amount: amount,
      lockDate: now,
      unlockDate: now.add(Duration(days: durationDays)),
      badgeName: badge['name']!,
      badgeEmoji: badge['emoji']!,
    );

    // Persist
    final index = locks.length;
    final serialized =
        '${lock.id}|${lock.amount}|${lock.lockDate.toIso8601String()}|${lock.unlockDate.toIso8601String()}|${lock.badgeName}|${lock.badgeEmoji}';
    await prefs.setString('$_keyLockPrefix$index', serialized);
    await prefs.setInt(_keyLockCount, index + 1);

    _cachedLocks = null; // invalidate cache
    return lock;
  }

  @override
  Future<int> getLockedAmount() async {
    final locks = await getSmartLocks();
    return locks
        .where((l) => !l.isMatured)
        .fold(0, (sum, l) => sum + l.amount);
  }

  @override
  Future<List<String>> getEarnedBadges() async {
    final locks = await getSmartLocks();
    return locks
        .where((l) => l.isMatured)
        .map((l) => '${l.badgeEmoji} ${l.badgeName}')
        .toList();
  }
}
