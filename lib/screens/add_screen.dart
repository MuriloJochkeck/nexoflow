import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/expense_categories.dart';
import '../providers/app_provider.dart';
import '../models/expense.dart';
import '../theme/app_theme.dart';
import '../widgets/category_picker.dart';
import '../widgets/stat_card.dart';

class AddScreen extends StatefulWidget {
  const AddScreen({super.key});

  @override
  State<AddScreen> createState() => _AddScreenState();
}

class _AddScreenState extends State<AddScreen> {
  final _formKey = GlobalKey<FormState>();
  final _valueController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _selectedCategory = ExpenseCategories.predefined.first;
  DateTime _selectedDate = DateTime.now();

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

    return Scaffold(
      appBar: AppBar(
        title: const Text('NexoFlow'),
        actions: [
          IconButton(
            icon: Icon(provider.isDarkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
            tooltip: provider.isDarkMode ? 'Modo claro' : 'Modo escuro',
            onPressed: () => provider.toggleTheme(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    label: 'Gastos este mês',
                    value: Expense.formatCurrency(provider.totalExpensesThisMonth),
                    icon: Icons.payments_outlined,
                    accentColor: AppColors.expense,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatCard(
                    label: 'Maior categoria',
                    value: provider.biggestExpenseCategory,
                    icon: Icons.pie_chart_outline,
                    accentColor: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Text(
              'Novo gasto',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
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
                      _DatePickerField(
                        selectedDate: _selectedDate,
                        onChanged: (date) => setState(() => _selectedDate = date),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: _submit,
                        icon: const Icon(Icons.add, size: 20),
                        label: const Text('Adicionar gasto'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final provider = Provider.of<AppProvider>(context, listen: false);

    final expense = Expense(
      value: Expense.parseValue(_valueController.text)!,
      category: _selectedCategory,
      date: _selectedDate,
      description: _descriptionController.text.trim(),
    );
    provider.addExpense(expense);

    _valueController.clear();
    _descriptionController.clear();
    setState(() {
      _selectedCategory = ExpenseCategories.predefined.first;
      _selectedDate = DateTime.now();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle_outline, color: Colors.white, size: 20),
            SizedBox(width: 10),
            Text('Gasto adicionado com sucesso!'),
          ],
        ),
      ),
    );
  }
}

class _DatePickerField extends StatelessWidget {
  const _DatePickerField({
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
