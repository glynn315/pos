import '../entities/sale.dart';

abstract class SalesRepository {
  Future<List<Sale>> getSales({
    String? status,
    String? paymentMethod,
    String? dateFrom,
    String? dateTo,
    int perPage,
  });

  Future<Sale> createSale({
    required List<Map<String, dynamic>> items,
    required String paymentMethod,
    required double amountPaid,
    double discountAmount,
    double taxAmount,
    String? notes,
  });

  Future<Sale> getSale(int id);

  Future<void> voidSale(int id);
}
