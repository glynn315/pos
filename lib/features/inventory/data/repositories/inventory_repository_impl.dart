import '../../domain/entities/inventory_log.dart';
import '../../domain/repositories/inventory_repository.dart';
import '../datasources/inventory_remote_datasource.dart';

class InventoryRepositoryImpl implements InventoryRepository {
  final InventoryRemoteDataSource _remoteDataSource;

  InventoryRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<InventoryLog>> getLogs({int? productId, String? type, String? dateFrom, String? dateTo}) =>
      _remoteDataSource.getLogs(productId: productId, type: type, dateFrom: dateFrom, dateTo: dateTo);

  @override
  Future<void> adjustStock({required int productId, required int quantity, required String type, String? notes}) =>
      _remoteDataSource.adjustStock({
        'product_id': productId,
        'quantity': quantity,
        'type': type,
        if (notes != null) 'notes': notes,
      });
}
