import '../domain/entities/product.dart';

class ProductMock {
  static const List<Product> products = [
    Product(id: 1, name: 'Coke', price: 25),
    Product(id: 2, name: 'Pepsi', price: 25),
    Product(id: 3, name: 'Bread', price: 30),
  ];
}
