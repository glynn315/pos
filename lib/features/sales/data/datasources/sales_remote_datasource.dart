import 'package:dio/dio.dart';
import '../../../../core/api/api_endpoints.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/sale_model.dart';

abstract class SalesRemoteDataSource {
  Future<List<SaleModel>> getSales({
    String? status,
    String? paymentMethod,
    String? dateFrom,
    String? dateTo,
    int perPage,
  });

  Future<SaleModel> createSale(Map<String, dynamic> body);

  Future<SaleModel> getSale(int id);

  Future<void> voidSale(int id);
}

class SalesRemoteDataSourceImpl implements SalesRemoteDataSource {
  final Dio _dio;

  SalesRemoteDataSourceImpl(this._dio);

  @override
  Future<List<SaleModel>> getSales({
    String? status,
    String? paymentMethod,
    String? dateFrom,
    String? dateTo,
    int perPage = 50,
  }) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.sales,
        queryParameters: {
          if (status != null) 'status': status,
          if (paymentMethod != null) 'payment_method': paymentMethod,
          if (dateFrom != null) 'date_from': dateFrom,
          if (dateTo != null) 'date_to': dateTo,
          'per_page': perPage,
        },
      );
      final data = response.data['data'] as List<dynamic>;
      return data.map((e) => SaleModel.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw _toException(e);
    }
  }

  @override
  Future<SaleModel> createSale(Map<String, dynamic> body) async {
    try {
      final response = await _dio.post(ApiEndpoints.sales, data: body);
      return SaleModel.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _toException(e);
    }
  }

  @override
  Future<SaleModel> getSale(int id) async {
    try {
      final response = await _dio.get(ApiEndpoints.sale(id));
      return SaleModel.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _toException(e);
    }
  }

  @override
  Future<void> voidSale(int id) async {
    try {
      await _dio.post(ApiEndpoints.voidSale(id));
    } on DioException catch (e) {
      throw _toException(e);
    }
  }

  ServerException _toException(DioException e) {
    if (e.error is ServerException) return e.error as ServerException;
    return ServerException(message: e.message ?? 'Sale operation failed', statusCode: e.response?.statusCode);
  }
}
