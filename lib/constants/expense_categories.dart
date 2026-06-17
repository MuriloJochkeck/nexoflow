import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ExpenseCategories {
  static const List<String> predefined = [
    'Alimentação',
    'Transporte',
    'Lazer',
    'Moradia',
    'Saúde',
    'Educação',
  ];

  static List<String> allAvailable(List<String> custom) {
    final seen = <String>{};
    final result = <String>[];
    for (final category in [...predefined, ...custom]) {
      if (seen.add(category)) result.add(category);
    }
    return result;
  }

  static bool isPredefined(String category) => predefined.contains(category);

  static IconData iconFor(String category) {
    switch (category) {
      case 'Alimentação':
        return Icons.restaurant_outlined;
      case 'Transporte':
        return Icons.directions_bus_outlined;
      case 'Lazer':
        return Icons.movie_outlined;
      case 'Moradia':
        return Icons.home_outlined;
      case 'Saúde':
        return Icons.medical_services_outlined;
      case 'Educação':
        return Icons.school_outlined;
      default:
        return Icons.more_horiz;
    }
  }

  static Color colorFor(String category) {
    switch (category) {
      case 'Alimentação':
        return const Color(0xFFF97316);
      case 'Transporte':
        return const Color(0xFF3B82F6);
      case 'Lazer':
        return const Color(0xFF8B5CF6);
      case 'Moradia':
        return const Color(0xFF10B981);
      case 'Saúde':
        return const Color(0xFFEF4444);
      case 'Educação':
        return const Color(0xFF06B6D4);
      default:
        return AppColors.primary;
    }
  }
}
