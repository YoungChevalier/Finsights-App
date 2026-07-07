import 'package:flutter/material.dart';
import '../models/social_feed_item.dart';
import 'social_feed_provider.dart';

/// Mock implementation of [SocialFeedProvider] with hardcoded data.
class MockSocialFeedProvider implements SocialFeedProvider {
  late final List<SocialFeedItem> _items;

  MockSocialFeedProvider() {
    final now = DateTime.now();
    _items = [
      SocialFeedItem(
        id: 'f1',
        username: 'Priya',
        avatarLetter: 'P',
        avatarColor: const Color(0xFF1DE9B6),
        type: FeedEventType.skinUnlock,
        title: 'unlocked a new skin!',
        subtitle: '🎨 "Midnight Aurora" profile theme',
        icon: Icons.auto_awesome_rounded,
        accentColors: const [Color(0xFFE040FB), Color(0xFF7C4DFF)],
        timestamp: now.subtract(const Duration(minutes: 3)),
        fireReactions: 12,
        clapReactions: 5,
      ),
      SocialFeedItem(
        id: 'f2',
        username: 'Rahul',
        avatarLetter: 'R',
        avatarColor: const Color(0xFFFF6D00),
        type: FeedEventType.questComplete,
        title: 'completed No-Spend Saturday quest',
        subtitle: '🏆 Earned 150 coins + "Frugal King" badge',
        icon: Icons.emoji_events_rounded,
        accentColors: const [Color(0xFFFFD700), Color(0xFFFFA000)],
        timestamp: now.subtract(const Duration(minutes: 12)),
        fireReactions: 24,
        clapReactions: 18,
      ),
      SocialFeedItem(
        id: 'f3',
        username: 'You',
        avatarLetter: 'A',
        avatarColor: const Color(0xFF00E5FF),
        type: FeedEventType.levelUp,
        title: 'hit Level 6!',
        subtitle: '🚀 New title unlocked: "Smart Saver"',
        icon: Icons.rocket_launch_rounded,
        accentColors: const [Color(0xFF00E5FF), Color(0xFF1DE9B6)],
        timestamp: now.subtract(const Duration(minutes: 28)),
        isCurrentUser: true,
        fireReactions: 31,
        clapReactions: 22,
      ),
      SocialFeedItem(
        id: 'f4',
        username: 'Sneha',
        avatarLetter: 'S',
        avatarColor: const Color(0xFFFFD700),
        type: FeedEventType.savingsGoal,
        title: 'reached ₹5,000 savings goal!',
        subtitle: '🏦 Bank building unlocked in Future City',
        icon: Icons.account_balance_rounded,
        accentColors: const [Color(0xFF1DE9B6), Color(0xFF00897B)],
        timestamp: now.subtract(const Duration(hours: 1)),
        fireReactions: 45,
        clapReactions: 30,
      ),
      SocialFeedItem(
        id: 'f5',
        username: 'Ananya',
        avatarLetter: 'A',
        avatarColor: const Color(0xFFE040FB),
        type: FeedEventType.streakMilestone,
        title: 'achieved a 21-day streak! 🔥',
        subtitle: '💪 Longest streak in IIT Delhi this week',
        icon: Icons.local_fire_department_rounded,
        accentColors: const [Color(0xFFFF6D00), Color(0xFFFF1744)],
        timestamp: now.subtract(const Duration(hours: 2)),
        fireReactions: 56,
        clapReactions: 41,
      ),
      SocialFeedItem(
        id: 'f6',
        username: 'Vikram',
        avatarLetter: 'V',
        avatarColor: const Color(0xFF6C63FF),
        type: FeedEventType.badgeEarned,
        title: 'earned "Diamond Saver" badge',
        subtitle: '🛡️ Locked ₹500 for 30 days — badge unlocked!',
        icon: Icons.shield_rounded,
        accentColors: const [Color(0xFF7C4DFF), Color(0xFF536DFE)],
        timestamp: now.subtract(const Duration(hours: 3)),
        fireReactions: 19,
        clapReactions: 14,
      ),
      SocialFeedItem(
        id: 'f7',
        username: 'Meera',
        avatarLetter: 'M',
        avatarColor: const Color(0xFFFF5252),
        type: FeedEventType.questComplete,
        title: 'completed "Budget Master" quest',
        subtitle: '📊 Tracked expenses for 7 consecutive days',
        icon: Icons.task_alt_rounded,
        accentColors: const [Color(0xFF00C853), Color(0xFF2E7D32)],
        timestamp: now.subtract(const Duration(hours: 5)),
        fireReactions: 8,
        clapReactions: 11,
      ),
      SocialFeedItem(
        id: 'f8',
        username: 'Karthik',
        avatarLetter: 'K',
        avatarColor: const Color(0xFF00C853),
        type: FeedEventType.skinUnlock,
        title: 'unlocked "Neon Cyber" profile theme',
        subtitle: '🎮 Purchased with 500 coins',
        icon: Icons.palette_rounded,
        accentColors: const [Color(0xFF00E5FF), Color(0xFFE040FB)],
        timestamp: now.subtract(const Duration(hours: 8)),
        fireReactions: 15,
        clapReactions: 7,
      ),
    ];
  }

  @override
  Future<List<SocialFeedItem>> getFeed({int page = 0, int limit = 20}) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final start = page * limit;
    if (start >= _items.length) return [];
    final end = (start + limit).clamp(0, _items.length);
    return _items.sublist(start, end);
  }

  @override
  Future<void> toggleFireReaction(String itemId) async {
    final item = _items.firstWhere((i) => i.id == itemId);
    if (item.hasReactedFire) {
      item.fireReactions--;
      item.hasReactedFire = false;
    } else {
      item.fireReactions++;
      item.hasReactedFire = true;
    }
  }

  @override
  Future<void> toggleClapReaction(String itemId) async {
    final item = _items.firstWhere((i) => i.id == itemId);
    if (item.hasReactedClap) {
      item.clapReactions--;
      item.hasReactedClap = false;
    } else {
      item.clapReactions++;
      item.hasReactedClap = true;
    }
  }

  @override
  Future<List<SocialFeedItem>> refreshFeed() async {
    return getFeed(page: 0);
  }
}
