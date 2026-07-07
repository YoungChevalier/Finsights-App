import 'package:flutter/material.dart';

/// A short finance lesson card shown on the home screen.
class LessonCard {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> gradientColors;
  final String duration;   // e.g. "3 min"

  const LessonCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradientColors,
    required this.duration,
  });
}
