import '../../domain/entities/product.dart';

class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.name,
    required super.price,
    super.sku,
    super.categoryId,
    super.categoryName,
    super.stock,
    super.lowStockThreshold,
    super.isActive,
    super.description,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as int,
      name: json['name'] as String,
      price: double.parse(json['price'].toString()),
      sku: json['sku'] as String?,
      categoryId: json['category_id'] as int?,
      categoryName: json['category_name'] as String?,
      stock: json['stock'] as int? ?? 0,
      lowStockThreshold: json['low_stock_threshold'] as int? ?? 10,
      isActive: json['is_active'] as bool? ?? true,
      description: json['description'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'price': price,
        if (sku != null) 'sku': sku,
        if (categoryId != null) 'category_id': categoryId,
        'stock': stock,
        'low_stock_threshold': lowStockThreshold,
        'is_active': isActive,
        if (description != null) 'description': description,
      };

  factory ProductModel.fromEntity(Product product) => ProductModel(
        id: product.id,
        name: product.name,
        price: product.price,
        sku: product.sku,
        categoryId: product.categoryId,
        categoryName: product.categoryName,
        stock: product.stock,
        lowStockThreshold: product.lowStockThreshold,
        isActive: product.isActive,
        description: product.description,
      );
}
