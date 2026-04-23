import 'package:dio/dio.dart';
import '../../../../core/api/api_endpoints.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/product_model.dart';

abstract class ProductRemoteDataSource {
  Future<List<ProductModel>> getProducts({String? search, int? categoryId});
  Future<List<ProductModel>> getPricelist();
  Future<List<ProductModel>> getLowStock();
  Future<ProductModel> addProduct(ProductModel product);
  Future<ProductModel> updateProduct(ProductModel product);
  Future<void> deleteProduct(int id);
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  final Dio _dio;

  ProductRemoteDataSourceImpl(this._dio);

  @override
  Future<List<ProductModel>> getProducts({
    String? search,
    int? categoryId,
  }) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.products,
        queryParameters: {
          if (search != null && search.isNotEmpty) 'search': search,
          if (categoryId != null) 'category_id': categoryId,
          'per_page': 100,
        },
      );
      final data = response.data['data'] as List<dynamic>;
      return data
          .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _toServerException(e);
    }
  }

  @override
  Future<List<ProductModel>> getPricelist() async {
    try {
      final response = await _dio.get(ApiEndpoints.pricelist);
      final data = response.data['data'] as List<dynamic>;
      return data
          .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _toServerException(e);
    }
  }

  @override
  Future<List<ProductModel>> getLowStock() async {
    try {
      final response = await _dio.get(ApiEndpoints.lowStock);
      final data = response.data['data'] as List<dynamic>;
      return data
          .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _toServerException(e);
    }
  }

  @override
  Future<ProductModel> addProduct(ProductModel product) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.products,
        data: product.toJson(),
      );
      final data = response.data['data'] as Map<String, dynamic>;
      return ProductModel.fromJson(data);
    } on DioException catch (e) {
      throw _toServerException(e);
    }
  }

  @override
  Future<ProductModel> updateProduct(ProductModel product) async {
    try {
      final response = await _dio.put(
        ApiEndpoints.product(product.id),
        data: product.toJson(),
      );
      final data = response.data['data'] as Map<String, dynamic>;
      return ProductModel.fromJson(data);
    } on DioException catch (e) {
      throw _toServerException(e);
    }
  }

  @override
  Future<void> deleteProduct(int id) async {
    try {
      await _dio.delete(ApiEndpoints.product(id));
    } on DioException catch (e) {
      throw _toServerException(e);
    }
  }

  ServerException _toServerException(DioException e) {
    if (e.error is ServerException) return e.error as ServerException;
    return ServerException(
      message: e.message ?? 'Product operation failed',
      statusCode: e.response?.statusCode,
    );
  }
}
