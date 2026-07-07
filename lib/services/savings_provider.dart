import '../models/smart_lock.dart';

/// Abstract interface for savings data.
///
/// Swap [MockSavingsProvider] for a real bank API implementation
/// (e.g. RazorpaySavingsProvider) without touching any UI code.
///
/// ```dart
/// // In production:
/// final SavingsProvider provider = RazorpaySavingsProvider(apiKey: '...');
///
/// // For development:
/// final SavingsProvider provider = MockSavingsProvider();
/// ```
abstract class SavingsProvider {
  /// Get the current savings balance in ₹.
  Future<int> getBalance();

  /// Add funds to the savings balance.
  Future<int> addFunds(int amount);

  /// Get all active and matured smart locks.
  Future<List<SmartLock>> getSmartLocks();

  /// Create a new smart lock for [amount] lasting [durationDays].
  /// Returns the created SmartLock.
  Future<SmartLock> createSmartLock(int amount, int durationDays);

  /// Get total locked amount across all active smart locks.
  Future<int> getLockedAmount();

  /// Get list of earned badge names (from matured locks).
  Future<List<String>> getEarnedBadges();
}
