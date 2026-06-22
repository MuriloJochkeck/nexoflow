import 'package:intl/intl.dart';

class Expense {
  final double value;
  final String category;
  final DateTime date;
  final String description;

  Expense({
    required this.value,
    required this.category,
    required this.date,
    required this.description,
  });

  String get formattedValue => formatCurrency(value);
  String get formattedDate => DateFormat('dd/MM/yyyy').format(date);

  static String formatCurrency(double value) {
    return 'R\$ ${value.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  static double? parseValue(String value) {
    final sanitized = value.trim().replaceAll(RegExp(r'[^0-9,.]'), '');
    final normalized = sanitized.contains(',')
        ? sanitized.replaceAll('.', '').replaceAll(',', '.')
        : sanitized;
    return double.tryParse(normalized);
  }
}
