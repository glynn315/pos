import '../../domain/entities/dashboard_summary.dart';

class DashboardSummaryModel extends DashboardSummary {
  const DashboardSummaryModel({
    required super.revenue,
    required super.grossProfit,
    required super.expenses,
    required super.netProfit,
    required super.transactionsCount,
    required super.avgSale,
  });

  factory DashboardSummaryModel.fromJson(Map<String, dynamic> json) =>
      DashboardSummaryModel(
        revenue: double.parse((json['revenue'] ?? 0).toString()),
        grossProfit: double.parse((json['gross_profit'] ?? 0).toString()),
        expenses: double.parse((json['expenses'] ?? 0).toString()),
        netProfit: double.parse((json['net_profit'] ?? 0).toString()),
        transactionsCount: (json['transactions_count'] ?? 0) as int,
        avgSale: double.parse((json['avg_sale'] ?? 0).toString()),
      );
}
