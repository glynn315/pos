import 'package:dio/dio.dart';
import '../../../../core/api/api_endpoints.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/inventory_log_model.dart';

abstract class InventoryRemoteDataSource {
  Future<List<InventoryLogModel>> getLogs({int? productId, String? type, String? dateFrom, String? dateTo});
  Future<void> adjustStock(Map<String, dynamic> data);
}

class InventoryRemoteDataSourceImpl implements InventoryRemoteDataSource {
  final Dio _dio;

  InventoryRemoteDataSourceImpl(this._dio);

  @override
  Future<List<InventoryLogModel>> getLogs({int? productId, String? type, String? dateFrom, String? dateTo}) async {
    try {
      final response = await _dio.get(ApiEndpoints.inventory, queryParameters: {
        if (productId != null) 'product_id': productId,
        if (type != null) 'type': type,
        if (dateFrom != null) 'date_from': dateFrom,
        if (dateTo != null) 'date_to': dateTo,
        'per_page': 100,
      });
      final data = response.data['data'] as List<dynamic>;
      return data.map((e) => InventoryLogModel.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw _toException(e);
    }
  }

  @override
  Future<void> adjustStock(Map<String, dynamic> data) async {
    try {
      await _dio.post(ApiEndpoints.inventoryAdjust, data: data);
    } on DioException catch (e) {
      throw _toException(e);
    }
  }

  ServerException _toException(DioException e) {
    if (e.error is ServerException) return e.error as ServerException;
    return ServerException(message: e.message ?? 'Inventory operation failed', statusCode: e.response?.statusCode);
  }
}
