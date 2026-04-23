import '../../domain/entities/sale.dart';
import '../../domain/repositories/sales_repository.dart';
import '../datasources/sales_remote_datasource.dart';

class SalesRepositoryImpl implements SalesRepository {
  final SalesRemoteDataSource _remoteDataSource;

  SalesRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<Sale>> getSales({
    String? status,
    String? paymentMethod,
    String? dateFrom,
    String? dateTo,
    int perPage = 50,
  }) =>
      _remoteDataSource.getSales(
        status: status,
        paymentMethod: paymentMethod,
        dateFrom: dateFrom,
        dateTo: dateTo,
        perPage: perPage,
      );

  @override
  Future<Sale> createSale({
    required List<Map<String, dynamic>> items,
    required String paymentMethod,
    required double amountPaid,
    double discountAmount = 0,
    double taxAmount = 0,
    String? notes,
  }) =>
      _remoteDataSource.createSale({
        'items': items,
        'payment_method': paymentMethod,
        'amount_paid': amountPaid,
        'discount_amount': discountAmount,
        'tax_amount': taxAmount,
        if (notes != null) 'notes': notes,
      });

  @override
  Future<Sale> getSale(int id) => _remoteDataSource.getSale(id);

  @override
  Future<void> voidSale(int id) => _remoteDataSource.voidSale(id);
}
