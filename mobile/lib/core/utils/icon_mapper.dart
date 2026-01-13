import 'package:flutter/material.dart';

class IconMapper {
  static IconData getIcon(String name) {
    switch (name) {
      case 'home':
        return Icons.home;
      case 'apps':
        return Icons.apps;
      case 'person':
        return Icons.person;
      case 'schedule':
        return Icons.schedule;
      case 'assignment':
        return Icons.assignment;
      default:
        return Icons.circle;
    }
  }
}
