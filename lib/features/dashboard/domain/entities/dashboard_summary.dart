import 'package:equatable/equatable.dart';

class DashboardSummary extends Equatable {
  final double revenue;
  final double grossProfit;
  final double expenses;
  final double netProfit;
  final int transactionsCount;
  final double avgSale;

  const DashboardSummary({
    required this.revenue,
    required this.grossProfit,
    required this.expenses,
    required this.netProfit,
    required this.transactionsCount,
    required this.avgSale,
  });

  @override
  List<Object?> get props => [revenue, grossProfit, expenses, netProfit, transactionsCount, avgSale];
}
