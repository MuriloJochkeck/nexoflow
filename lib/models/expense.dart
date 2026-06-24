import 'package:intl/intl.dart';

class Expense {
  final int? id;
  final double value;
  final String category;
  final DateTime date;
  final String description;

  Expense({
    this.id,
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

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'value': value,
      'category': category,
      'date': date.toIso8601String(),
      'description': description,
    };
  }

  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'] as int?,
      value: map['value'] as double,
      category: map['category'] as String,
      date: DateTime.parse(map['date'] as String),
      description: map['description'] as String,
    );
  }

  // Necessário para o updateExpense localizar o item certo na lista em memória,
  // já que agora os objetos têm id único.
  Expense copyWith({
    int? id,
    double? value,
    String? category,
    DateTime? date,
    String? description,
  }) {
    return Expense(
      id: id ?? this.id,
      value: value ?? this.value,
      category: category ?? this.category,
      date: date ?? this.date,
      description: description ?? this.description,
    );
  }
}