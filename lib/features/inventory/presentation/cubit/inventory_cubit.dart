import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/inventory_repository.dart';
import 'inventory_state.dart';

class InventoryCubit extends Cubit<InventoryState> {
  final InventoryRepository _repository;

  InventoryCubit(this._repository) : super(const InventoryInitial());

  Future<void> loadLogs({int? productId, String? type}) async {
    emit(const InventoryLoading());
    try {
      final logs = await _repository.getLogs(productId: productId, type: type);
      emit(InventoryLoaded(logs));
    } catch (e) {
      emit(InventoryError(e.toString()));
    }
  }

  Future<void> adjustStock({
    required int productId,
    required int quantity,
    required String type,
    String? notes,
  }) async {
    emit(const InventoryLoading());
    try {
      await _repository.adjustStock(productId: productId, quantity: quantity, type: type, notes: notes);
      await loadLogs();
    } catch (e) {
      emit(InventoryError(e.toString()));
    }
  }
}
