import 'package:equatable/equatable.dart';

class Expense extends Equatable {
  final int id;
  final String description;
  final double amount;
  final String category;
  final DateTime date;
  final String? notes;
  final String? createdBy;

  const Expense({
    required this.id,
    required this.description,
    required this.amount,
    required this.category,
    required this.date,
    this.notes,
    this.createdBy,
  });

  @override
  List<Object?> get props => [id, description, amount, category, date];
}
