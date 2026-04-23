import 'package:equatable/equatable.dart';
import '../../domain/entities/dashboard_summary.dart';
import '../../../sales/domain/entities/sale.dart';
import '../../../product/domain/entities/product.dart';

sealed class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => [];
}

class DashboardInitial extends DashboardState {
  const DashboardInitial();
}

class DashboardLoading extends DashboardState {
  const DashboardLoading();
}

class DashboardLoaded extends DashboardState {
  final DashboardSummary summary;
  final List<Sale> recentSales;
  final List<Product> lowStockProducts;
  final String period;

  const DashboardLoaded({
    required this.summary,
    required this.recentSales,
    required this.lowStockProducts,
    required this.period,
  });

  @override
  List<Object?> get props => [summary, recentSales, lowStockProducts, period];
}

class DashboardError extends DashboardState {
  final String message;
  const DashboardError(this.message);

  @override
  List<Object?> get props => [message];
}
