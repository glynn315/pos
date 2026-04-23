import 'package:equatable/equatable.dart';
import 'sale_item.dart';

class Sale extends Equatable {
  final int id;
  final String transactionNumber;
  final String? cashierName;
  final double totalAmount;
  final String paymentMethod;
  final String status;
  final DateTime createdAt;
  final int itemsCount;
  final List<SaleItem>? items;

  const Sale({
    required this.id,
    required this.transactionNumber,
    this.cashierName,
    required this.totalAmount,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
    required this.itemsCount,
    this.items,
  });

  bool get isVoid => status == 'void';
  bool get isCompleted => status == 'completed';

  @override
  List<Object?> get props => [id, transactionNumber, totalAmount, paymentMethod, status, createdAt];
}
