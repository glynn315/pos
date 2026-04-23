import '../../mock/product_mock.dart';
import '../models/product_model.dart';

abstract class ProductLocalDataSource {
  Future<List<ProductModel>> getProducts();
}

class ProductLocalDataSourceImpl implements ProductLocalDataSource {
  @override
  Future<List<ProductModel>> getProducts() async {
    return ProductMock.products
        .map((p) => ProductModel.fromEntity(p))
        .toList();
  }
}
