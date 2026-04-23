import 'package:dio/dio.dart';
import '../../../../core/api/api_endpoints.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/dashboard_summary_model.dart';

abstract class DashboardRemoteDataSource {
  Future<DashboardSummaryModel> getSummary(String period);
}

class DashboardRemoteDataSourceImpl implements DashboardRemoteDataSource {
  final Dio _dio;

  DashboardRemoteDataSourceImpl(this._dio);

  @override
  Future<DashboardSummaryModel> getSummary(String period) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.dashboardSummary,
        queryParameters: {'period': period},
      );
      final data = response.data['data'] as Map<String, dynamic>? ?? response.data as Map<String, dynamic>;
      return DashboardSummaryModel.fromJson(data);
    } on DioException catch (e) {
      if (e.error is ServerException) throw e.error as ServerException;
      throw ServerException(message: e.message ?? 'Failed to load dashboard', statusCode: e.response?.statusCode);
    }
  }
}
