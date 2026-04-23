import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../sales/domain/repositories/sales_repository.dart';
import 'pos_state.dart';

class PosCubit extends Cubit<PosCheckoutState> {
  final SalesRepository _salesRepository;

  PosCubit(this._salesRepository) : super(const PosCheckoutIdle());

  Future<void> checkout({
    required List<Map<String, dynamic>> items,
    required String paymentMethod,
    required double amountPaid,
    double discountAmount = 0,
    double taxAmount = 0,
    String? notes,
  }) async {
    emit(const PosCheckoutLoading());
    try {
      final sale = await _salesRepository.createSale(
        items: items,
        paymentMethod: paymentMethod,
        amountPaid: amountPaid,
        discountAmount: discountAmount,
        taxAmount: taxAmount,
        notes: notes,
      );
      emit(PosCheckoutSuccess(sale.transactionNumber));
    } catch (e) {
      emit(PosCheckoutError(e.toString()));
    }
  }

  void reset() => emit(const PosCheckoutIdle());
}
