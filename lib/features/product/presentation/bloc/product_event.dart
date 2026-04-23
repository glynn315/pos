import 'package:equatable/equatable.dart';
import '../../domain/entities/product.dart';

abstract class ProductEvent extends Equatable {
  const ProductEvent();

  @override
  List<Object?> get props => [];
}

class LoadProducts extends ProductEvent {
  const LoadProducts();
}

class AddProduct extends ProductEvent {
  final String name;
  final double price;
  final int stock;
  final int? categoryId;
  final String? sku;
  final String? description;

  const AddProduct({
    required this.name,
    required this.price,
    this.stock = 0,
    this.categoryId,
    this.sku,
    this.description,
  });

  @override
  List<Object?> get props => [name, price, stock, categoryId, sku, description];
}

class UpdateProduct extends ProductEvent {
  final Product product;

  const UpdateProduct(this.product);

  @override
  List<Object?> get props => [product];
}

class DeleteProduct extends ProductEvent {
  final int id;

  const DeleteProduct(this.id);

  @override
  List<Object?> get props => [id];
}
