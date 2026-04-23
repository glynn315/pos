import 'package:equatable/equatable.dart';

class SaleItem extends Equatable {
  final int productId;
  final String productName;
  final int quantity;
  final double unitPrice;
  final double discount;
  final double subtotal;

  const SaleItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    this.discount = 0,
    required this.subtotal,
  });

  @override
  List<Object?> get props => [productId, productName, quantity, unitPrice, discount, subtotal];
}
