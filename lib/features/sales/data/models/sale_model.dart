import '../../domain/entities/sale.dart';
import '../../domain/entities/sale_item.dart';

class SaleItemModel extends SaleItem {
  const SaleItemModel({
    required super.productId,
    required super.productName,
    required super.quantity,
    required super.unitPrice,
    super.discount,
    required super.subtotal,
  });

  factory SaleItemModel.fromJson(Map<String, dynamic> json) => SaleItemModel(
        productId: json['product_id'] as int,
        productName: json['product_name'] as String? ?? '',
        quantity: json['quantity'] as int,
        unitPrice: double.parse(json['unit_price'].toString()),
        discount: double.parse((json['discount'] ?? 0).toString()),
        subtotal: double.parse(json['subtotal'].toString()),
      );
}

class SaleModel extends Sale {
  const SaleModel({
    required super.id,
    required super.transactionNumber,
    super.cashierName,
    required super.totalAmount,
    required super.paymentMethod,
    required super.status,
    required super.createdAt,
    required super.itemsCount,
    super.items,
  });

  factory SaleModel.fromJson(Map<String, dynamic> json) {
    final itemsJson = json['items'] as List<dynamic>?;
    return SaleModel(
      id: json['id'] as int,
      transactionNumber: json['transaction_number'] as String,
      cashierName: json['cashier_name'] as String?,
      totalAmount: double.parse(json['total_amount'].toString()),
      paymentMethod: json['payment_method'] as String,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      itemsCount: json['items_count'] as int? ?? 0,
      items: itemsJson
          ?.map((e) => SaleItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
