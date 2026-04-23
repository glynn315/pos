import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/sale.dart';
import '../cubit/sales_cubit.dart';
import '../cubit/sales_state.dart';

class SalesPage extends StatefulWidget {
  const SalesPage({super.key});

  @override
  State<SalesPage> createState() => _SalesPageState();
}

class _SalesPageState extends State<SalesPage> {
  String _filterMethod = 'all';
  int _filterPeriod = 0;
  final _periods = ['Today', 'Week', 'Month'];

  @override
  void initState() {
    super.initState();
    context.read<SalesCubit>().loadSales();
  }

  String? _dateFrom() {
    final now = DateTime.now();
    switch (_filterPeriod) {
      case 0: return DateFormat('yyyy-MM-dd').format(now);
      case 1: return DateFormat('yyyy-MM-dd').format(now.subtract(const Duration(days: 7)));
      case 2: return DateFormat('yyyy-MM-dd').format(DateTime(now.year, now.month, 1));
      default: return null;
    }
  }

  void _applyFilter() {
    context.read<SalesCubit>().loadSales(
      paymentMethod: _filterMethod == 'all' ? null : _filterMethod,
      dateFrom: _dateFrom(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cur = NumberFormat.currency(locale: 'en_PH', symbol: '₱', decimalDigits: 2);

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Sales History'),
        actions: [
          IconButton(icon: const Icon(Icons.filter_list_rounded), onPressed: _showFilterSheet),
          const SizedBox(width: 4),
        ],
      ),
      body: BlocBuilder<SalesCubit, SalesState>(
        builder: (context, state) {
          if (state is SalesLoading || state is SalesInitial) {
            return Column(children: [
              const Divider(height: 1),
              _SummaryBar(cur: cur, total: 0, count: 0, filterPeriod: _filterPeriod, periods: _periods, onPeriodChange: (i) { setState(() => _filterPeriod = i); _applyFilter(); }, filterMethod: _filterMethod, onClearFilter: () { setState(() => _filterMethod = 'all'); _applyFilter(); }),
              const Expanded(child: Center(child: CircularProgressIndicator(color: AppColors.primary))),
            ]);
          }
          if (state is SalesError) {
            return Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.error_outline, size: 48, color: AppColors.danger),
                const SizedBox(height: 12),
                Text(state.message, style: const TextStyle(color: AppColors.textSecondary)),
                const SizedBox(height: 16),
                ElevatedButton(onPressed: _applyFilter, child: const Text('Retry')),
              ]),
            );
          }
          if (state is SalesLoaded) {
            final completed = state.sales.where((s) => s.isCompleted).toList();
            final total = completed.fold(0.0, (s, t) => s + t.totalAmount);

            return Column(children: [
              const Divider(height: 1),
              _SummaryBar(cur: cur, total: total, count: completed.length, filterPeriod: _filterPeriod, periods: _periods, onPeriodChange: (i) { setState(() => _filterPeriod = i); _applyFilter(); }, filterMethod: _filterMethod, onClearFilter: () { setState(() => _filterMethod = 'all'); _applyFilter(); }),
              const Divider(height: 1),
              Expanded(
                child: state.sales.isEmpty
                    ? const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.receipt_long_outlined, size: 52, color: AppColors.textMuted),
                        SizedBox(height: 12),
                        Text('No transactions found', style: TextStyle(color: AppColors.textMuted, fontSize: 15)),
                      ]))
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: state.sales.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (_, i) => _TxnCard(txn: state.sales[i], currency: cur, onTap: () => _showDetail(state.sales[i])),
                      ),
              ),
            ]);
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Filter by Payment', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.text)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8, runSpacing: 8,
              children: ['all', 'cash', 'card', 'gcash', 'maya', 'bank_transfer'].map((m) {
                final sel = _filterMethod == m;
                return GestureDetector(
                  onTap: () {
                    setState(() => _filterMethod = m);
                    _applyFilter();
                    Navigator.pop(context);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: sel ? AppColors.primary : AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(m == 'all' ? 'All Methods' : m.toUpperCase(),
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: sel ? Colors.white : AppColors.textSecondary)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showDetail(Sale txn) {
    final cur = NumberFormat.currency(locale: 'en_PH', symbol: '₱', decimalDigits: 2);
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(color: txn.isVoid ? AppColors.dangerLight : AppColors.successLight, borderRadius: BorderRadius.circular(12)),
                child: Icon(txn.isVoid ? Icons.cancel_outlined : Icons.check_circle_outline_rounded, color: txn.isVoid ? AppColors.danger : AppColors.success, size: 24),
              ),
              const SizedBox(width: 12),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(txn.transactionNumber, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.text)),
                Text(DateFormat('MMM d, y  h:mm a').format(txn.createdAt), style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
              ]),
              const Spacer(),
              _StatusBadge(txn.status),
            ]),
            const SizedBox(height: 20),
            _DetailRow('Cashier', txn.cashierName ?? '—'),
            _DetailRow('Items', '${txn.itemsCount} items'),
            _DetailRow('Payment', txn.paymentMethod.toUpperCase()),
            _DetailRow('Total', cur.format(txn.totalAmount), highlight: true),
            const SizedBox(height: 16),
            if (txn.isCompleted) ...[
              SizedBox(width: double.infinity, height: 48, child: OutlinedButton.icon(onPressed: () {}, icon: const Icon(Icons.print_outlined, size: 18), label: const Text('Print Receipt'))),
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: SizedBox(
                  width: double.infinity, height: 48,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger, side: const BorderSide(color: AppColors.danger)),
                    onPressed: () {
                      Navigator.pop(context);
                      context.read<SalesCubit>().voidSale(txn.id);
                    },
                    icon: const Icon(Icons.block_outlined, size: 18),
                    label: const Text('Void Transaction'),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _SummaryBar extends StatelessWidget {
  final NumberFormat cur;
  final double total;
  final int count;
  final int filterPeriod;
  final List<String> periods;
  final void Function(int) onPeriodChange;
  final String filterMethod;
  final VoidCallback onClearFilter;

  const _SummaryBar({required this.cur, required this.total, required this.count, required this.filterPeriod, required this.periods, required this.onPeriodChange, required this.filterMethod, required this.onClearFilter});

  @override
  Widget build(BuildContext context) => Container(
        color: AppColors.surface,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(children: [
          Row(children: [
            SizedBox(
              height: 32,
              child: ListView.separated(
                shrinkWrap: true,
                scrollDirection: Axis.horizontal,
                itemCount: periods.length,
                separatorBuilder: (_, _) => const SizedBox(width: 6),
                itemBuilder: (_, i) => GestureDetector(
                  onTap: () => onPeriodChange(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: filterPeriod == i ? AppColors.primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: filterPeriod == i ? AppColors.primary : AppColors.border),
                    ),
                    child: Text(periods[i], style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: filterPeriod == i ? Colors.white : AppColors.textSecondary)),
                  ),
                ),
              ),
            ),
            const Spacer(),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(cur.format(total), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.text)),
              Text('$count sales', style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
            ]),
          ]),
          if (filterMethod != 'all') ...[
            const SizedBox(height: 8),
            Row(children: [
              const Text('Filter: ', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(12)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(filterMethod.toUpperCase(), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primary)),
                  const SizedBox(width: 6),
                  GestureDetector(onTap: onClearFilter, child: const Icon(Icons.close, size: 14, color: AppColors.primary)),
                ]),
              ),
            ]),
          ],
        ]),
      );
}

class _DetailRow extends StatelessWidget {
  final String label, value;
  final bool highlight;
  const _DetailRow(this.label, this.value, {this.highlight = false});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(children: [
          Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          const Spacer(),
          Text(value, style: TextStyle(fontSize: highlight ? 16 : 14, fontWeight: highlight ? FontWeight.w800 : FontWeight.w600, color: highlight ? AppColors.primary : AppColors.text)),
        ]),
      );
}

class _TxnCard extends StatelessWidget {
  final Sale txn;
  final NumberFormat currency;
  final VoidCallback onTap;
  const _TxnCard({required this.txn, required this.currency, required this.onTap});

  Color _methodColor(String m) {
    switch (m) {
      case 'cash': return AppColors.success;
      case 'card': return AppColors.primary;
      case 'gcash': return const Color(0xFF0066FF);
      case 'maya': return const Color(0xFF00C9A7);
      default: return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
          child: Row(children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(color: txn.isVoid ? AppColors.dangerLight : AppColors.surfaceVariant, borderRadius: BorderRadius.circular(12)),
              child: Icon(txn.isVoid ? Icons.cancel_outlined : Icons.receipt_outlined, size: 22, color: txn.isVoid ? AppColors.danger : AppColors.textSecondary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text('#${txn.transactionNumber.split('-').last}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.text)),
                  const SizedBox(width: 8),
                  _StatusBadge(txn.status),
                ]),
                const SizedBox(height: 4),
                Text(
                  '${txn.cashierName ?? '—'}  •  ${DateFormat('MMM d, h:mm a').format(txn.createdAt)}',
                  style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
              ]),
            ),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(currency.format(txn.totalAmount),
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: txn.isVoid ? AppColors.textMuted : AppColors.text, decoration: txn.isVoid ? TextDecoration.lineThrough : null)),
              const SizedBox(height: 5),
              Row(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: _methodColor(txn.paymentMethod).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
                  child: Text(txn.paymentMethod.toUpperCase(), style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: _methodColor(txn.paymentMethod))),
                ),
                const SizedBox(width: 6),
                Text('${txn.itemsCount} items', style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
              ]),
            ]),
          ]),
        ),
      );
}

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge(this.status);

  @override
  Widget build(BuildContext context) {
    final isVoid = status == 'void';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(color: isVoid ? AppColors.dangerLight : AppColors.successLight, borderRadius: BorderRadius.circular(6)),
      child: Text(status.toUpperCase(), style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: isVoid ? AppColors.danger : AppColors.success)),
    );
  }
}
