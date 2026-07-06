import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/expense_categories.dart';
import '../providers/app_provider.dart';

/// Widget customizado de formulário que simula um Dropdown para seleção de categorias.
/// Ao ser clicado, abre um painel inferior (BottomSheet) rico para seleção e gerenciamento de categorias.
class CategoryPickerField extends StatelessWidget {
  const CategoryPickerField({
    super.key,
    required this.customCategories,
    required this.selectedCategory,
    required this.onChanged,
    required this.onCreateCategory,
    this.onEditCategory,
    this.onDeleteCategory,
  });

  final List<String> customCategories;
  final String selectedCategory;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onCreateCategory;
  final void Function(String, String)? onEditCategory;
  final void Function(String)? onDeleteCategory;

  /// Abre o painel inferior para seleção ou criação de categoria.
  Future<void> _openPicker(BuildContext context) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _CategoryPickerSheet(
        selectedCategory: selectedCategory,
        customCategories: customCategories,
        onCreateCategory: onCreateCategory,
        onEditCategory: onEditCategory,
        onDeleteCategory: onDeleteCategory,
      ),
    );

    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = ExpenseCategories.colorFor(selectedCategory);
    final isCustom = !ExpenseCategories.isPredefined(selectedCategory);

    return InkWell(
      onTap: () => _openPicker(context),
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
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: isDark ? 0.2 : 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                ExpenseCategories.iconFor(selectedCategory),
                size: 20,
                color: accent,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Categoria',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    selectedCategory,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  if (isCustom)
                    Text(
                      'Categoria personalizada',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
                      ),
                    ),
                ],
              ),
            ),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
            ),
          ],
        ),
      ),
    );
  }
}

/// Painel inferior contendo a interface para selecionar, criar, editar e excluir categorias.
class _CategoryPickerSheet extends StatefulWidget {
  const _CategoryPickerSheet({
    required this.selectedCategory,
    required this.customCategories,
    required this.onCreateCategory,
    this.onEditCategory,
    this.onDeleteCategory,
  });

  final String selectedCategory;
  final List<String> customCategories;
  final ValueChanged<String> onCreateCategory;
  final void Function(String, String)? onEditCategory;
  final void Function(String)? onDeleteCategory;

  @override
  State<_CategoryPickerSheet> createState() => _CategoryPickerSheetState();
}

class _CategoryPickerSheetState extends State<_CategoryPickerSheet> {
  final _customController = TextEditingController();
  bool _showCustomInput = false;
  String? _customError;

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  /// Valida e cria uma nova categoria personalizada a partir do texto digitado.
  void _createCategory() {
    final name = _customController.text.trim();
    if (name.isEmpty) {
      setState(() => _customError = 'Digite o nome da categoria');
      return;
    }
    final provider = Provider.of<AppProvider>(context, listen: false);
    if (ExpenseCategories.isPredefined(name) || provider.customCategories.contains(name)) {
      setState(() => _customError = 'Essa categoria já existe');
      return;
    }

    widget.onCreateCategory(name);
    Navigator.pop(context, name);
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final currentCustomCategories = provider.customCategories;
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
                'Escolha a categoria',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: isDark ? const Color(0xFFF1F5F9) : const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 16),
              _CategoryGrid(
                categories: ExpenseCategories.predefined,
                selectedCategory: widget.selectedCategory,
                isDark: isDark,
              ),
              if (currentCustomCategories.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text(
                  'Suas categorias',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 10),
                _CategoryGrid(
                  categories: currentCustomCategories,
                  selectedCategory: widget.selectedCategory,
                  isDark: isDark,
                  onEditCategory: widget.onEditCategory,
                  onDeleteCategory: widget.onDeleteCategory,
                ),
              ],
              const SizedBox(height: 16),
              if (!_showCustomInput)
                OutlinedButton.icon(
                  onPressed: () => setState(() {
                    _showCustomInput = true;
                    _customError = null;
                  }),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Nova categoria'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: BorderSide(
                      color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                    ),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                )
              else ...[
                TextField(
                  controller: _customController,
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: 'Nome da categoria',
                    hintText: 'Ex: Pets, Assinaturas...',
                    errorText: _customError,
                    prefixIcon: const Icon(Icons.edit_outlined),
                  ),
                  onChanged: (_) {
                    if (_customError != null) setState(() => _customError = null);
                  },
                  onSubmitted: (_) => _createCategory(),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => setState(() {
                          _showCustomInput = false;
                          _customController.clear();
                          _customError = null;
                        }),
                        child: const Text('Cancelar'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _createCategory,
                        child: const Text('Criar'),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Grid (Grade) que exibe as opções de categoria em formato de cartões interativos.
/// Suporta clique simples para seleção e clique longo para opções de edição/exclusão.
class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({
    required this.categories,
    required this.selectedCategory,
    required this.isDark,
    this.onEditCategory,
    this.onDeleteCategory,
  });

  final List<String> categories;
  final String selectedCategory;
  final bool isDark;
  final void Function(String, String)? onEditCategory;
  final void Function(String)? onDeleteCategory;

  /// Abre um BottomSheet com as opções de editar ou excluir a categoria.
  void _showCategoryOptions(BuildContext context, String category) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Editar categoria'),
              onTap: () {
                Navigator.pop(context);
                _showEditCategoryDialog(context, category);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text('Excluir categoria', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                _showDeleteConfirm(context, category);
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Exibe um diálogo de confirmação antes de excluir a categoria.
  void _showDeleteConfirm(BuildContext context, String category) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir categoria?'),
        content: Text('Tem certeza que deseja excluir a categoria "$category"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () {
              if (onDeleteCategory != null) onDeleteCategory!(category);
              Navigator.pop(context);
            },
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
  }

  /// Exibe um diálogo com campo de texto para renomear uma categoria.
  void _showEditCategoryDialog(BuildContext context, String category) {
    final controller = TextEditingController(text: category);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Editar categoria'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Novo nome'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final newName = controller.text.trim();
              if (newName.isNotEmpty && newName != category) {
                if (onEditCategory != null) onEditCategory!(category, newName);
              }
              Navigator.pop(context);
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 2.4,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        final selected = category == selectedCategory;
        final accent = ExpenseCategories.colorFor(category);

        return Material(
          color: Colors.transparent,
          child: GestureDetector(
            onLongPress: onEditCategory != null && onDeleteCategory != null
                ? () => _showCategoryOptions(context, category)
                : null,
            child: InkWell(
              onTap: () => Navigator.pop(context, category),
              borderRadius: BorderRadius.circular(14),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: selected
                    ? accent.withValues(alpha: isDark ? 0.25 : 0.12)
                    : (isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC)),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: selected
                      ? accent
                      : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                  width: selected ? 1.5 : 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    ExpenseCategories.iconFor(category),
                    size: 20,
                    color: selected ? accent : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      category,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                        color: selected
                            ? (isDark ? const Color(0xFFF1F5F9) : const Color(0xFF0F172A))
                            : (isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569)),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (selected) Icon(Icons.check_circle, size: 18, color: accent),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
}
