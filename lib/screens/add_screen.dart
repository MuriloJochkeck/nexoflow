import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/expense_categories.dart';
import '../providers/app_provider.dart';
import '../models/expense.dart';
import '../theme/app_theme.dart';
import '../widgets/category_picker.dart';
import '../widgets/stat_card.dart';

/// Tela principal para adição de novas despesas.
/// Contém um resumo rápido dos gastos do mês e o formulário de cadastro.
class AddScreen extends StatefulWidget {
  const AddScreen({super.key});

  @override
  State<AddScreen> createState() => _AddScreenState();
}

class _AddScreenState extends State<AddScreen> {
  // Chave global para validar e gerenciar o estado do formulário
  final _formKey = GlobalKey<FormState>();
  
  // Controladores de texto para ler os valores digitados pelo usuário
  final _valueController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  // Estado local para a categoria e a data selecionadas no formulário
  String _selectedCategory = ExpenseCategories.predefined.first;
  DateTime _selectedDate = DateTime.now();

  @override
  void dispose() {
    // É importante descartar os controllers para evitar vazamento de memória
    _valueController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Obtém acesso ao provider para ler dados e disparar ações
    final provider = Provider.of<AppProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('NexoFlow'),
        actions: [
          // Botão para alternar entre os temas claro e escuro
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
            // Linha contendo os cartões de resumo (Estatísticas rápidas)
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
            
            // Título da seção do formulário
            Text(
              'Novo gasto',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569),
              ),
            ),
            const SizedBox(height: 12),
            
            // Cartão contendo o formulário de cadastro de despesa
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Campo de entrada de valor da despesa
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
                      
                      // Componente para seleção de categoria (permite criar/editar categorias customizadas)
                      CategoryPickerField(
                        customCategories: provider.customCategories,
                        selectedCategory: _selectedCategory,
                        onChanged: (category) => setState(() => _selectedCategory = category),
                        onCreateCategory: provider.addCustomCategory,
                        onEditCategory: (oldName, newName) {
                          provider.editCustomCategory(oldName, newName);
                          // Se a categoria editada era a atualmente selecionada, atualiza a seleção para o novo nome
                          if (_selectedCategory == oldName) {
                            setState(() => _selectedCategory = newName);
                          }
                        },
                        onDeleteCategory: (category) {
                          provider.deleteCustomCategory(category);
                          // Se a categoria deletada era a atualmente selecionada, reseta para a primeira categoria padrão
                          if (_selectedCategory == category) {
                            setState(() => _selectedCategory = ExpenseCategories.predefined.first);
                          }
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // Campo de entrada para a descrição da despesa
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
                      
                      // Componente customizado para seleção da data
                      _DatePickerField(
                        selectedDate: _selectedDate,
                        onChanged: (date) => setState(() => _selectedDate = date),
                      ),
                      const SizedBox(height: 24),
                      
                      // Botão de envio do formulário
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

  /// Valida o formulário, cria a despesa através do provider e exibe um feedback ao usuário.
  void _submit() {
    // Interrompe se o formulário for inválido
    if (!_formKey.currentState!.validate()) return;

    // Obtém o provider com `listen: false` porque estamos dentro de um callback (ação do usuário)
    final provider = Provider.of<AppProvider>(context, listen: false);

    // Cria o objeto de despesa e envia para o provider persistir
    final expense = Expense(
      value: Expense.parseValue(_valueController.text)!,
      category: _selectedCategory,
      date: _selectedDate,
      description: _descriptionController.text.trim(),
    );
    provider.addExpense(expense);

    // Reseta os campos do formulário para o estado inicial
    _valueController.clear();
    _descriptionController.clear();
    setState(() {
      _selectedCategory = ExpenseCategories.predefined.first;
      _selectedDate = DateTime.now();
    });

    // Exibe um alerta visual (SnackBar) confirmando a adição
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

/// Widget customizado para seleção de data.
/// Renderiza uma área clicável que abre o seletor de data padrão do Material Design.
class _DatePickerField extends StatelessWidget {
  const _DatePickerField({
    required this.selectedDate,
    required this.onChanged,
  });

  /// Data atualmente selecionada a ser exibida.
  final DateTime selectedDate;
  
  /// Callback disparado quando o usuário escolhe uma nova data no calendário.
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: () async {
        // Exibe o diálogo de seleção de data do Flutter
        final date = await showDatePicker(
          context: context,
          initialDate: selectedDate,
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
        );
        // Se o usuário selecionou uma data (não cancelou), chama o callback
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
            // Formata a data para garantir que dia e mês tenham 2 dígitos (ex: 05/09/2023)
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
