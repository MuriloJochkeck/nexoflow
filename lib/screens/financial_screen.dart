import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/section_title.dart';
import '../widgets/stat_card.dart';

class FinancialScreen extends StatelessWidget {
  const FinancialScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textMuted = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final comparison = provider.expenseIncreasePercentage;
    final comparisonColor = comparison > 0 ? AppColors.expense : AppColors.success;

    return Scaffold(
      appBar: AppBar(title: const Text('Financeiro')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    label: 'Total este mês',
                    value: 'R\$ ${provider.totalExpensesThisMonth.toStringAsFixed(2).replaceAll('.', ',')}',
                    icon: Icons.account_balance_wallet_outlined,
                    accentColor: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatCard(
                    label: 'Maior categoria',
                    value: provider.biggestExpenseCategory,
                    icon: Icons.pie_chart_outline,
                    accentColor: AppColors.secondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: comparisonColor.withValues(alpha: isDark ? 0.2 : 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        comparison > 0 ? Icons.trending_up : Icons.trending_down,
                        color: comparisonColor,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Comparação com mês anterior',
                            style: TextStyle(fontSize: 13, color: textMuted),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${comparison > 0 ? '+' : ''}${comparison.toStringAsFixed(1)}%',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: comparisonColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            InsightBanner(text: provider.financialInsight),
            const SizedBox(height: 28),
            const SectionTitle(title: 'Gastos por Categoria', icon: Icons.donut_large),
            const SizedBox(height: 12),
            ChartCard(
              child: provider.expensesByCategory.isEmpty
                  ? Center(
                      child: Text(
                        'Nenhum gasto registrado',
                        style: TextStyle(color: textMuted),
                      ),
                    )
                  : PieChart(
                      PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 36,
                        sections: provider.expensesByCategory.entries.map((e) {
                          final index = provider.expensesByCategory.keys.toList().indexOf(e.key);
                          final color = AppColors.chartPalette[index % AppColors.chartPalette.length];
                          return PieChartSectionData(
                            value: e.value,
                            title: '${e.key}\nR\$ ${e.value.toStringAsFixed(0)}',
                            color: color,
                            radius: 52,
                            titleStyle: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: isDark ? Colors.white : const Color(0xFF0F172A),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
            ),
            const SizedBox(height: 28),
            const SectionTitle(title: 'Comparação Mensal', icon: Icons.bar_chart),
            const SizedBox(height: 12),
            ChartCard(
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: [
                    provider.totalExpensesLastMonth,
                    provider.totalExpensesThisMonth,
                  ].reduce((a, b) => a > b ? a : b) * 1.2 + 1,
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: 50,
                    getDrawingHorizontalLine: (value) => FlLine(
                      color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                      strokeWidth: 1,
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: [
                    BarChartGroupData(
                      x: 0,
                      barRods: [
                        BarChartRodData(
                          toY: provider.totalExpensesLastMonth,
                          color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
                          width: 40,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                        ),
                      ],
                    ),
                    BarChartGroupData(
                      x: 1,
                      barRods: [
                        BarChartRodData(
                          toY: provider.totalExpensesThisMonth,
                          color: AppColors.primary,
                          width: 40,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                        ),
                      ],
                    ),
                  ],
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) => Text(
                          'R\$${value.toInt()}',
                          style: TextStyle(fontSize: 10, color: textMuted),
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final labels = ['Mês passado', 'Este mês'];
                          final index = value.toInt();
                          if (index < 0 || index >= labels.length) return const SizedBox.shrink();
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              labels[index],
                              style: TextStyle(fontSize: 11, color: textMuted),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
