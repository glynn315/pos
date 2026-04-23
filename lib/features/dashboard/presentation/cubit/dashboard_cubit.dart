import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/datasources/dashboard_remote_datasource.dart';
import '../../data/models/dashboard_summary_model.dart';
import '../../../sales/domain/repositories/sales_repository.dart';
import '../../../sales/domain/entities/sale.dart';
import '../../../product/domain/repositories/product_repository.dart';
import '../../../product/domain/entities/product.dart';
import 'dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  final DashboardRemoteDataSource _dashboardDataSource;
  final SalesRepository _salesRepository;
  final ProductRepository _productRepository;

  DashboardCubit(
    this._dashboardDataSource,
    this._salesRepository,
    this._productRepository,
  ) : super(const DashboardInitial());

  Future<void> loadSummary([String period = 'today']) async {
    emit(const DashboardLoading());
    try {
      final results = await Future.wait([
        _dashboardDataSource.getSummary(period),
        _salesRepository.getSales(perPage: 5),
        _productRepository.getPricelist(),
      ]);

      final summary = results[0] as DashboardSummaryModel;
      final recentSales = List<Sale>.from(results[1] as List);
      final allProducts = List<Product>.from(results[2] as List);
      final lowStock = allProducts.where((p) => p.isLowStock || p.isOutOfStock).toList();

      emit(DashboardLoaded(
        summary: summary,
        recentSales: recentSales,
        lowStockProducts: lowStock,
        period: period,
      ));
    } catch (e) {
      emit(DashboardError(e.toString()));
    }
  }
}
