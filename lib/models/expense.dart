import 'package:intl/intl.dart';

/// Modelo de dados que representa uma Despesa financeira.
/// Contém as propriedades básicas de uma despesa e métodos auxiliares
/// para formatação e conversão de dados.
class Expense {
  /// Identificador único da despesa gerado pelo banco de dados. 
  /// Pode ser nulo caso a despesa ainda não tenha sido persistida.
  final int? id;

  /// Valor monetário da despesa.
  final double value;

  /// Categoria à qual a despesa pertence (ex: Alimentação, Transporte).
  final String category;

  /// Data em que a despesa ocorreu ou foi registrada.
  final DateTime date;

  /// Breve descrição ou anotação sobre a despesa.
  final String description;

  /// Construtor padrão da Despesa.
  Expense({
    this.id,
    required this.value,
    required this.category,
    required this.date,
    required this.description,
  });

  /// Retorna o valor da despesa formatado como uma string de moeda (Ex: R$ 150,00).
  String get formattedValue => formatCurrency(value);

  /// Retorna a data da despesa formatada no padrão brasileiro (DD/MM/YYYY).
  String get formattedDate => DateFormat('dd/MM/yyyy').format(date);

  /// Método estático utilitário para formatar qualquer valor `double` em formato de moeda (Real Brasileiro).
  static String formatCurrency(double value) {
    return 'R\$ ${value.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  /// Converte uma string digitada pelo usuário em um valor `double` válido.
  /// Lida com diferentes formatos, substituindo vírgulas por pontos se necessário,
  /// e ignora caracteres inválidos. Retorna null se não for possível converter.
  static double? parseValue(String value) {
    // Remove qualquer caractere que não seja número, vírgula ou ponto
    final sanitized = value.trim().replaceAll(RegExp(r'[^0-9,.]'), '');
    
    // Normaliza para o formato numérico esperado pelo Dart (com ponto decimal)
    final normalized = sanitized.contains(',')
        ? sanitized.replaceAll('.', '').replaceAll(',', '.')
        : sanitized;
        
    return double.tryParse(normalized);
  }

  /// Converte a instância de `Expense` atual em um `Map` chave-valor.
  /// Esse formato é necessário para inserção/atualização no banco de dados SQLite.
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'value': value,
      'category': category,
      'date': date.toIso8601String(), // Datas são salvas como strings no padrão ISO-8601
      'description': description,
    };
  }

  /// Cria uma nova instância de `Expense` a partir de um `Map` vindo do banco de dados.
  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'] as int?,
      value: map['value'] as double,
      category: map['category'] as String,
      date: DateTime.parse(map['date'] as String), // Converte a string ISO-8601 de volta para DateTime
      description: map['description'] as String,
    );
  }

  /// Cria uma cópia da despesa atual, permitindo modificar valores específicos
  /// enquanto mantém os não modificados iguais aos originais.
  /// 
  /// Necessário para o `updateExpense` localizar o item certo na lista em memória,
  /// já que agora os objetos têm id único.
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