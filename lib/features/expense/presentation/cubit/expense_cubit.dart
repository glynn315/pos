import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/expense_repository.dart';
import 'expense_state.dart';

class ExpenseCubit extends Cubit<ExpenseState> {
  final ExpenseRepository _repository;

  ExpenseCubit(this._repository) : super(const ExpenseInitial());

  Future<void> loadExpenses({String? category, String? dateFrom, String? dateTo}) async {
    emit(const ExpenseLoading());
    try {
      final expenses = await _repository.getExpenses(
        category: category,
        dateFrom: dateFrom,
        dateTo: dateTo,
      );
      emit(ExpenseLoaded(expenses));
    } catch (e) {
      emit(ExpenseError(e.toString()));
    }
  }

  Future<void> addExpense({
    required String description,
    required double amount,
    required String category,
    required DateTime date,
    String? notes,
  }) async {
    emit(const ExpenseLoading());
    try {
      await _repository.addExpense(
        description: description,
        amount: amount,
        category: category,
        date: date,
        notes: notes,
      );
      await loadExpenses();
    } catch (e) {
      emit(ExpenseError(e.toString()));
    }
  }

  Future<void> deleteExpense(int id) async {
    emit(const ExpenseLoading());
    try {
      await _repository.deleteExpense(id);
      await loadExpenses();
    } catch (e) {
      emit(ExpenseError(e.toString()));
    }
  }
}
