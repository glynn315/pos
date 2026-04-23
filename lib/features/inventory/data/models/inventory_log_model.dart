import '../../domain/entities/inventory_log.dart';

class InventoryLogModel extends InventoryLog {
  const InventoryLogModel({
    required super.id,
    required super.productId,
    required super.productName,
    required super.quantity,
    required super.type,
    super.notes,
    required super.createdAt,
    super.createdBy,
  });

  factory InventoryLogModel.fromJson(Map<String, dynamic> json) =>
      InventoryLogModel(
        id: json['id'] as int,
        productId: json['product_id'] as int,
        productName: json['product_name'] as String? ?? '',
        quantity: json['quantity'] as int,
        type: json['type'] as String,
        notes: json['notes'] as String?,
        createdAt: DateTime.parse(json['created_at'] as String),
        createdBy: json['created_by'] as String?,
      );
}
