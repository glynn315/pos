import '../../domain/entities/expense.dart';

class ExpenseModel extends Expense {
  const ExpenseModel({
    required super.id,
    required super.description,
    required super.amount,
    required super.category,
    required super.date,
    super.notes,
    super.createdBy,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) => ExpenseModel(
        id: json['id'] as int,
        description: json['description'] as String,
        amount: double.parse(json['amount'].toString()),
        category: json['category'] as String,
        date: DateTime.parse(json['date'] as String),
        notes: json['notes'] as String?,
        createdBy: json['created_by'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'description': description,
        'amount': amount,
        'category': category,
        'date': date.toIso8601String().split('T').first,
        if (notes != null) 'notes': notes,
      };
}
