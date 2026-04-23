import 'package:dio/dio.dart';
import '../../../../core/api/api_endpoints.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/employee_model.dart';

abstract class EmployeeRemoteDataSource {
  Future<List<EmployeeModel>> getEmployees();
  Future<EmployeeModel> addEmployee(Map<String, dynamic> data);
  Future<EmployeeModel> updateEmployee(EmployeeModel employee);
  Future<void> deleteEmployee(int id);
}

class EmployeeRemoteDataSourceImpl implements EmployeeRemoteDataSource {
  final Dio _dio;

  EmployeeRemoteDataSourceImpl(this._dio);

  @override
  Future<List<EmployeeModel>> getEmployees() async {
    try {
      final response = await _dio.get(ApiEndpoints.employees);
      final data = response.data['data'] as List<dynamic>;
      return data.map((e) => EmployeeModel.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw _toException(e);
    }
  }

  @override
  Future<EmployeeModel> addEmployee(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post(ApiEndpoints.employees, data: data);
      return EmployeeModel.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _toException(e);
    }
  }

  @override
  Future<EmployeeModel> updateEmployee(EmployeeModel employee) async {
    try {
      final response = await _dio.put(ApiEndpoints.employee(employee.id), data: employee.toJson());
      return EmployeeModel.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _toException(e);
    }
  }

  @override
  Future<void> deleteEmployee(int id) async {
    try {
      await _dio.delete(ApiEndpoints.employee(id));
    } on DioException catch (e) {
      throw _toException(e);
    }
  }

  ServerException _toException(DioException e) {
    if (e.error is ServerException) return e.error as ServerException;
    return ServerException(message: e.message ?? 'Employee operation failed', statusCode: e.response?.statusCode);
  }
}
