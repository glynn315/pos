import '../entities/product.dart';

abstract class ProductRepository {
  Future<List<Product>> getProducts({String? search, int? categoryId});
  Future<List<Product>> getPricelist();
  Future<Product> addProduct(Product product);
  Future<Product> updateProduct(Product product);
  Future<void> deleteProduct(int id);
}
