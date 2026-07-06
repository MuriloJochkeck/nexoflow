import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Classe utilitária para gerenciar as categorias de despesas.
/// Contém categorias predefinidas, ícones e cores associados a cada uma.
class ExpenseCategories {
  /// Lista de categorias padrão disponibilizadas nativamente pelo aplicativo.
  static const List<String> predefined = [
    'Alimentação',
    'Transporte',
    'Lazer',
    'Moradia',
    'Saúde',
    'Educação',
  ];

  /// Retorna uma lista contendo as categorias predefinidas mais as customizadas.
  /// Remove quaisquer categorias duplicadas preservando a ordem.
  /// 
  /// [custom] Lista de categorias adicionadas pelo usuário.
  static List<String> allAvailable(List<String> custom) {
    final seen = <String>{};
    final result = <String>[];
    
    // Concatena as categorias predefinidas com as customizadas
    // e filtra as duplicadas utilizando um Set (`seen`).
    for (final category in [...predefined, ...custom]) {
      if (seen.add(category)) result.add(category);
    }
    return result;
  }

  /// Verifica se uma dada [category] é uma das categorias predefinidas do sistema.
  static bool isPredefined(String category) => predefined.contains(category);

  /// Retorna o ícone correspondente a uma [category] específica.
  /// Caso a categoria não seja reconhecida ou seja customizada, 
  /// retorna um ícone genérico (`Icons.more_horiz`).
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

  /// Retorna a cor correspondente a uma [category] específica.
  /// Se for uma categoria customizada, retorna a cor primária do aplicativo.
  static Color colorFor(String category) {
    switch (category) {
      case 'Alimentação':
        return const Color(0xFFF97316); // Laranja
      case 'Transporte':
        return const Color(0xFF3B82F6); // Azul
      case 'Lazer':
        return const Color(0xFF8B5CF6); // Roxo
      case 'Moradia':
        return const Color(0xFF10B981); // Verde
      case 'Saúde':
        return const Color(0xFFEF4444); // Vermelho
      case 'Educação':
        return const Color(0xFF06B6D4); // Ciano
      default:
        return AppColors.primary; // Cor primária para customizadas
    }
  }
}
