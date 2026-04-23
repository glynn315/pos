import 'package:dio/dio.dart';
import '../../../../core/api/api_endpoints.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/expense_model.dart';

abstract class ExpenseRemoteDataSource {
  Future<List<ExpenseModel>> getExpenses({String? category, String? dateFrom, String? dateTo});
  Future<ExpenseModel> addExpense(Map<String, dynamic> data);
  Future<ExpenseModel> updateExpense(ExpenseModel expense);
  Future<void> deleteExpense(int id);
}

class ExpenseRemoteDataSourceImpl implements ExpenseRemoteDataSource {
  final Dio _dio;

  ExpenseRemoteDataSourceImpl(this._dio);

  @override
  Future<List<ExpenseModel>> getExpenses({String? category, String? dateFrom, String? dateTo}) async {
    try {
      final response = await _dio.get(ApiEndpoints.expenses, queryParameters: {
        if (category != null) 'category': category,
        if (dateFrom != null) 'date_from': dateFrom,
        if (dateTo != null) 'date_to': dateTo,
        'per_page': 100,
      });
      final data = response.data['data'] as List<dynamic>;
      return data.map((e) => ExpenseModel.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw _toException(e);
    }
  }

  @override
  Future<ExpenseModel> addExpense(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post(ApiEndpoints.expenses, data: data);
      return ExpenseModel.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _toException(e);
    }
  }

  @override
  Future<ExpenseModel> updateExpense(ExpenseModel expense) async {
    try {
      final response = await _dio.put(ApiEndpoints.expense(expense.id), data: expense.toJson());
      return ExpenseModel.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _toException(e);
    }
  }

  @override
  Future<void> deleteExpense(int id) async {
    try {
      await _dio.delete(ApiEndpoints.expense(id));
    } on DioException catch (e) {
      throw _toException(e);
    }
  }

  ServerException _toException(DioException e) {
    if (e.error is ServerException) return e.error as ServerException;
    return ServerException(message: e.message ?? 'Expense operation failed', statusCode: e.response?.statusCode);
  }
}
