import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/sales_repository.dart';
import 'sales_state.dart';

class SalesCubit extends Cubit<SalesState> {
  final SalesRepository _repository;

  SalesCubit(this._repository) : super(const SalesInitial());

  Future<void> loadSales({
    String? status,
    String? paymentMethod,
    String? dateFrom,
    String? dateTo,
  }) async {
    emit(const SalesLoading());
    try {
      final sales = await _repository.getSales(
        status: status,
        paymentMethod: paymentMethod,
        dateFrom: dateFrom,
        dateTo: dateTo,
      );
      emit(SalesLoaded(sales));
    } catch (e) {
      emit(SalesError(e.toString()));
    }
  }

  Future<void> voidSale(int id) async {
    try {
      await _repository.voidSale(id);
      await loadSales();
    } catch (e) {
      emit(SalesError(e.toString()));
    }
  }
}
