import 'package:equatable/equatable.dart';

class Product extends Equatable {
  final int id;
  final String name;
  final double price;
  final String? sku;
  final int? categoryId;
  final String? categoryName;
  final int stock;
  final int lowStockThreshold;
  final bool isActive;
  final String? description;

  const Product({
    required this.id,
    required this.name,
    required this.price,
    this.sku,
    this.categoryId,
    this.categoryName,
    this.stock = 0,
    this.lowStockThreshold = 10,
    this.isActive = true,
    this.description,
  });

  bool get isLowStock => stock > 0 && stock <= lowStockThreshold;
  bool get isOutOfStock => stock == 0;

  Product copyWith({
    int? id,
    String? name,
    double? price,
    String? sku,
    int? categoryId,
    String? categoryName,
    int? stock,
    int? lowStockThreshold,
    bool? isActive,
    String? description,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      sku: sku ?? this.sku,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      stock: stock ?? this.stock,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      isActive: isActive ?? this.isActive,
      description: description ?? this.description,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        price,
        sku,
        categoryId,
        categoryName,
        stock,
        lowStockThreshold,
        isActive,
        description,
      ];
}
