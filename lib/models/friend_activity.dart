import 'package:flutter/material.dart';

/// A single entry in the friends activity feed.
class FriendActivity {
  final String name;
  final String action;     // e.g. "just saved ₹50"
  final String timeAgo;    // e.g. "2m ago"
  final Color avatarColor;
  final String avatarLetter;

  const FriendActivity({
    required this.name,
    required this.action,
    required this.timeAgo,
    required this.avatarColor,
    required this.avatarLetter,
  });
}
