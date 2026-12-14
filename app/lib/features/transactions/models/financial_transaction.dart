import 'package:cloud_firestore/cloud_firestore.dart';

class FinancialTransaction {
  final String id;
  final String type;
  final int amountMinor;
  final String description;
  final String categoryId;
  final String currency;
  final DateTime? date;

  const FinancialTransaction({
    required this.id,
    required this.type,
    required this.amountMinor,
    required this.description,
    required this.categoryId,
    required this.currency,
    required this.date,
  });

  bool get isIncome => type == 'income';

  double get amount => amountMinor / 100;

  static const incomeCategories = {
    'salary': 'Salario',
    'freelance': 'Trabajo independiente',
    'sales': 'Ventas',
    'other_income': 'Otros ingresos',
  };

  static const expenseCategories = {
    'food': 'Alimentación',
    'transport': 'Transporte',
    'housing': 'Vivienda',
    'services': 'Servicios',
    'health': 'Salud',
    'education': 'Educación',
    'entertainment': 'Entretenimiento',
    'shopping': 'Compras',
    'other_expense': 'Otros gastos',
  };

  String get categoryName {
    final categories =
        isIncome ? incomeCategories : expenseCategories;

    return categories[categoryId] ?? 'Otros';
  }

  factory FinancialTransaction.fromMap(
    String id,
    Map<String, dynamic> data,
  ) {
    return FinancialTransaction(
      id: id,
      type: data['type'] as String,
      amountMinor: data['amountMinor'] as int,
      description: data['description'] as String,
      categoryId: data['categoryId'] as String,
      currency: data['currency'] as String,
      date: (data['date'] as Timestamp?)?.toDate(),
    );
  }
}