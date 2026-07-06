import 'package:flutter/material.dart';

/// Um cartão (Card) projetado para exibir estatísticas ou resumos financeiros de forma elegante.
/// Usado comumente no topo das telas para destacar métricas principais.
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.accentColor,
  });

  /// O título ou rótulo da estatística (ex: "Total este mês").
  final String label;

  /// O valor numérico ou texto em destaque (ex: "R$ 1.500,00").
  final String value;

  /// O ícone representativo exibido no canto superior do cartão.
  final IconData icon;

  /// A cor de destaque utilizada no ícone e no fundo translúcido dele.
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Container do ícone com fundo colorido translúcido
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: isDark ? 0.2 : 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: accentColor, size: 20),
            ),
            const SizedBox(height: 12),
            
            // Rótulo da estatística
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 4),
            
            // Valor em destaque
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

