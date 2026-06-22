import 'package:flutter/material.dart';

/// Item de atividade exibido no dashboard do Hardy Analytics.
class AnalyticsActivityItem {
  const AnalyticsActivityItem({
    required this.title,
    required this.description,
    required this.time,
    required this.icon,
  });

  final String title;
  final String description;
  final String time;
  final IconData icon;
}
