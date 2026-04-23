import '../entities/inventory_log.dart';

abstract class InventoryRepository {
  Future<List<InventoryLog>> getLogs({int? productId, String? type, String? dateFrom, String? dateTo});
  Future<void> adjustStock({required int productId, required int quantity, required String type, String? notes});
}
