import '../../domain/entities/expense.dart';
import '../../domain/repositories/expense_repository.dart';
import '../datasources/expense_remote_datasource.dart';
import '../models/expense_model.dart';

class ExpenseRepositoryImpl implements ExpenseRepository {
  final ExpenseRemoteDataSource _remoteDataSource;

  ExpenseRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<Expense>> getExpenses({String? category, String? dateFrom, String? dateTo}) =>
      _remoteDataSource.getExpenses(category: category, dateFrom: dateFrom, dateTo: dateTo);

  @override
  Future<Expense> addExpense({
    required String description,
    required double amount,
    required String category,
    required DateTime date,
    String? notes,
  }) =>
      _remoteDataSource.addExpense({
        'description': description,
        'amount': amount,
        'category': category,
        'date': date.toIso8601String().split('T').first,
        if (notes != null) 'notes': notes,
      });

  @override
  Future<Expense> updateExpense(Expense expense) =>
      _remoteDataSource.updateExpense(ExpenseModel(
        id: expense.id,
        description: expense.description,
        amount: expense.amount,
        category: expense.category,
        date: expense.date,
        notes: expense.notes,
        createdBy: expense.createdBy,
      ));

  @override
  Future<void> deleteExpense(int id) => _remoteDataSource.deleteExpense(id);
}
