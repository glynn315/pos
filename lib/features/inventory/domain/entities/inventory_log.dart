import 'package:equatable/equatable.dart';

class InventoryLog extends Equatable {
  final int id;
  final int productId;
  final String productName;
  final int quantity;
  final String type;
  final String? notes;
  final DateTime createdAt;
  final String? createdBy;

  const InventoryLog({
    required this.id,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.type,
    this.notes,
    required this.createdAt,
    this.createdBy,
  });

  String get typeLabel {
    switch (type) {
      case 'purchase':
        return 'Purchase';
      case 'adjustment':
        return 'Adjustment';
      case 'return':
        return 'Return';
      default:
        return type;
    }
  }

  @override
  List<Object?> get props => [id, productId, quantity, type, createdAt];
}
