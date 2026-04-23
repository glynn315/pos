import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_remote_datasource.dart';
import '../models/product_model.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource _remoteDataSource;

  ProductRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<Product>> getProducts({String? search, int? categoryId}) =>
      _remoteDataSource.getProducts(search: search, categoryId: categoryId);

  @override
  Future<List<Product>> getPricelist() => _remoteDataSource.getPricelist();

  @override
  Future<Product> addProduct(Product product) =>
      _remoteDataSource.addProduct(ProductModel.fromEntity(product));

  @override
  Future<Product> updateProduct(Product product) =>
      _remoteDataSource.updateProduct(ProductModel.fromEntity(product));

  @override
  Future<void> deleteProduct(int id) => _remoteDataSource.deleteProduct(id);
}
