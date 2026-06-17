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

  String get formattedValue => 'R\$ ${value.toStringAsFixed(2).replaceAll('.', ',')}';
  String get formattedDate => DateFormat('dd/MM/yyyy').format(date);
}