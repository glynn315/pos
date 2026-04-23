import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_local_datasource.dart';

// Placeholder: swap localDataSource for remoteDataSource when API is ready.
class ProductRepositoryImpl implements ProductRepository {
  final ProductLocalDataSource localDataSource;

  ProductRepositoryImpl(this.localDataSource);

  @override
  Future<List<Product>> getProducts() => localDataSource.getProducts();

  @override
  Future<void> addProduct(Product product) async {
    // TODO: call remote API
  }

  @override
  Future<void> updateProduct(Product product) async {
    // TODO: call remote API
  }

  @override
  Future<void> deleteProduct(int id) async {
    // TODO: call remote API
  }
}
