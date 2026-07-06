import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../constants/expense_categories.dart';
import '../models/expense.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/category_picker.dart';
import '../widgets/section_title.dart';
import '../widgets/stat_card.dart';

/// Tela que exibe o resumo financeiro, gráficos e histórico de despesas do usuário.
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
                    value: Expense.formatCurrency(provider.totalExpensesThisMonth),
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
            const SectionTitle(title: 'Gastos', icon: Icons.receipt_long_outlined),
            const SizedBox(height: 12),
            _ViewExpensesButton(textMuted: textMuted),
            const SizedBox(height: 28),
            const SectionTitle(title: 'Gastos por categoria', icon: Icons.donut_large),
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
                            title: '${e.key}\n${Expense.formatCurrency(e.value)}',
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
            const SectionTitle(title: 'Comparação mensal', icon: Icons.bar_chart),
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
                        reservedSize: 56,
                        getTitlesWidget: (value, meta) => Text(
                          Expense.formatCurrency(value),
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

/// Botão que abre a lista detalhada de despesas por categoria.
class _ViewExpensesButton extends StatelessWidget {
  const _ViewExpensesButton({required this.textMuted});

  final Color textMuted;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final provider = Provider.of<AppProvider>(context);
    final hasExpenses = provider.expensesThisMonth.isNotEmpty;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              hasExpenses
                  ? 'Escolha uma categoria para ver cada gasto.'
                  : 'Nenhum gasto registrado este mês.',
              style: TextStyle(color: textMuted),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: hasExpenses ? () => _openCategoryPicker(context) : null,
              icon: const Icon(Icons.visibility_outlined, size: 20),
              label: const Text('Ver gastos'),
              style: ElevatedButton.styleFrom(
                backgroundColor: isDark ? AppColors.primaryLight : AppColors.primary,
                foregroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openCategoryPicker(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _ExpenseCategorySheet(textMuted: textMuted),
    );
  }
}

/// BottomSheet (painel inferior) que lista as categorias e o total gasto em cada uma delas.
class _ExpenseCategorySheet extends StatelessWidget {
  const _ExpenseCategorySheet({required this.textMuted});

  final Color textMuted;

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? const Color(0xFF1E293B) : Colors.white;
    final entries = provider.expensesByCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(
          color: surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF475569) : const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Categorias',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.55,
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: entries.length,
                  separatorBuilder: (context, index) => Divider(
                    height: 1,
                    color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                  ),
                  itemBuilder: (context, index) {
                    final entry = entries[index];
                    final categoryExpenses = provider.expensesThisMonth
                        .where((expense) => expense.category == entry.key)
                        .toList();
                    final accent = ExpenseCategories.colorFor(entry.key);

                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
                      leading: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: isDark ? 0.22 : 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(ExpenseCategories.iconFor(entry.key), color: accent),
                      ),
                      title: Text(
                        entry.key,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        '${categoryExpenses.length} gasto${categoryExpenses.length == 1 ? '' : 's'}',
                        style: TextStyle(color: textMuted),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            Expense.formatCurrency(entry.value),
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          const Icon(Icons.chevron_right),
                        ],
                      ),
                      onTap: () {
                        Navigator.pop(context);
                        _openCategoryExpenses(context, entry.key, categoryExpenses);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openCategoryExpenses(
    BuildContext context,
    String category,
    List<Expense> expenses,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _CategoryExpensesSheet(
        category: category,
        expenses: expenses,
        textMuted: textMuted,
      ),
    );
  }
}

/// BottomSheet que exibe as despesas individuais de uma categoria selecionada.
class _CategoryExpensesSheet extends StatelessWidget {
  const _CategoryExpensesSheet({
    required this.category,
    required this.expenses,
    required this.textMuted,
  });

  final String category;
  final List<Expense> expenses;
  final Color textMuted;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? const Color(0xFF1E293B) : Colors.white;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(
          color: surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF475569) : const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                category,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.55,
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: expenses.length,
                  separatorBuilder: (context, index) => Divider(
                    height: 1,
                    color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                  ),
                  itemBuilder: (context, index) {
                    final expense = expenses[index];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
                      title: Text(
                        expense.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(expense.formattedDate, style: TextStyle(color: textMuted)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            expense.formattedValue,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          IconButton(
                            tooltip: 'Editar gasto',
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () => _openExpenseEditor(context, expense),
                          ),
                        ],
                      ),
                      onTap: () => _openExpenseEditor(context, expense),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openExpenseEditor(BuildContext context, Expense expense) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _ExpenseEditorSheet(expense: expense),
    );
  }
}

/// BottomSheet (painel inferior) contendo o formulário para editar ou excluir uma despesa existente.
class _ExpenseEditorSheet extends StatefulWidget {
  const _ExpenseEditorSheet({required this.expense});

  final Expense expense;

  @override
  State<_ExpenseEditorSheet> createState() => _ExpenseEditorSheetState();
}

class _ExpenseEditorSheetState extends State<_ExpenseEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _valueController;
  late final TextEditingController _descriptionController;
  late String _selectedCategory;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _valueController = TextEditingController(
      text: Expense.formatCurrency(widget.expense.value),
    );
    _descriptionController = TextEditingController(text: widget.expense.description);
    _selectedCategory = widget.expense.category;
    _selectedDate = widget.expense.date;
  }

  @override
  void dispose() {
    _valueController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? const Color(0xFF1E293B) : Colors.white;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(
          color: surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF475569) : const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Editar gasto',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _valueController,
                  decoration: const InputDecoration(
                    labelText: 'Valor (R\$)',
                    prefixIcon: Icon(Icons.payments_outlined),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return 'Campo obrigatório';
                    if (Expense.parseValue(value) == null) return 'Digite um valor válido';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                CategoryPickerField(
                  customCategories: provider.customCategories,
                  selectedCategory: _selectedCategory,
                  onChanged: (category) => setState(() => _selectedCategory = category),
                  onCreateCategory: provider.addCustomCategory,
                  onEditCategory: (oldName, newName) {
                    provider.editCustomCategory(oldName, newName);
                    if (_selectedCategory == oldName) {
                      setState(() => _selectedCategory = newName);
                    }
                  },
                  onDeleteCategory: (category) {
                    provider.deleteCustomCategory(category);
                    if (_selectedCategory == category) {
                      setState(() => _selectedCategory = ExpenseCategories.predefined.first);
                    }
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Descrição',
                    prefixIcon: Icon(Icons.description_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return 'Campo obrigatório';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                _EditorDateField(
                  selectedDate: _selectedDate,
                  onChanged: (date) => setState(() => _selectedDate = date),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () => _save(provider),
                  icon: const Icon(Icons.save_outlined, size: 20),
                  label: const Text('Salvar alterações'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => _delete(provider),
                  icon: const Icon(Icons.delete_outline, size: 20),
                  label: const Text('Excluir gasto'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Valida o formulário e salva as alterações feitas na despesa no banco de dados.
  void _save(AppProvider provider) {
    if (!_formKey.currentState!.validate()) return;

    provider.updateExpense(
      widget.expense,
      Expense(
        value: Expense.parseValue(_valueController.text)!,
        category: _selectedCategory,
        date: _selectedDate,
        description: _descriptionController.text.trim(),
      ),
    );
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Gasto atualizado com sucesso!')),
    );
  }

  /// Exclui a despesa atual do banco de dados e da lista em memória.
  void _delete(AppProvider provider) {
    provider.removeExpense(widget.expense);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Gasto excluído com sucesso!')),
    );
  }
}

/// Componente de seleção de data reutilizável utilizado dentro do formulário de edição de despesas.
class _EditorDateField extends StatelessWidget {
  const _EditorDateField({
    required this.selectedDate,
    required this.onChanged,
  });

  final DateTime selectedDate;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: selectedDate,
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
        );
        if (date != null) onChanged(date);
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today_outlined,
              size: 20,
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
            ),
            const SizedBox(width: 12),
            Text(
              '${selectedDate.day.toString().padLeft(2, '0')}/${selectedDate.month.toString().padLeft(2, '0')}/${selectedDate.year}',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
            ),
            const Spacer(),
            Text(
              'Alterar',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
