import 'package:flutter/material.dart';

/// One finding shown on the Insights screen, e.g. "You focus best 9–11 AM".
/// Not stored in the database: InsightsEngine calculates it from sessions.
class Insight {
  final String title; // "Best time of day"
  final String finding; // "You focus best 9–11 AM."
  final String advice; // "Plan hard topics then."
  final IconData icon; // e.g. Icons.wb_sunny

  const Insight({
    required this.title,
    required this.finding,
    required this.advice,
    required this.icon,
  });
}
