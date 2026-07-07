import 'package:flutter/material.dart';

/// The type of social feed event.
enum FeedEventType {
  skinUnlock,
  questComplete,
  levelUp,
  savingsGoal,
  streakMilestone,
  badgeEarned,
}

/// A single card in the social activity feed.
class SocialFeedItem {
  final String id;
  final String username;
  final String avatarLetter;
  final Color avatarColor;
  final FeedEventType type;
  final String title;          // e.g. "unlocked a new skin!"
  final String? subtitle;      // optional detail
  final IconData icon;
  final List<Color> accentColors;
  final DateTime timestamp;
  final bool isCurrentUser;
  int fireReactions;
  int clapReactions;
  bool hasReactedFire;
  bool hasReactedClap;

  SocialFeedItem({
    required this.id,
    required this.username,
    required this.avatarLetter,
    required this.avatarColor,
    required this.type,
    required this.title,
    this.subtitle,
    required this.icon,
    required this.accentColors,
    required this.timestamp,
    this.isCurrentUser = false,
    this.fireReactions = 0,
    this.clapReactions = 0,
    this.hasReactedFire = false,
    this.hasReactedClap = false,
  });

  /// Relative time string (e.g. "2m ago", "1h ago").
  String get timeAgo {
    final diff = DateTime.now().difference(timestamp);
    if (diff.inMinutes < 1) return 'now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}
