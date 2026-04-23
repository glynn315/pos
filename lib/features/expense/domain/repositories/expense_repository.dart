import '../entities/expense.dart';

abstract class ExpenseRepository {
  Future<List<Expense>> getExpenses({String? category, String? dateFrom, String? dateTo});
  Future<Expense> addExpense({required String description, required double amount, required String category, required DateTime date, String? notes});
  Future<Expense> updateExpense(Expense expense);
  Future<void> deleteExpense(int id);
}
