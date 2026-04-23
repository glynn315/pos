import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';

class SalesPage extends StatefulWidget {
  const SalesPage({super.key});

  @override
  State<SalesPage> createState() => _SalesPageState();
}

class _SalesPageState extends State<SalesPage> {
  String _filterMethod = 'all';
  int _filterPeriod = 0;
  final _periods = ['Today', 'Week', 'Month'];

  static final _all = [
    _Txn('TXN-20260423-00047', 'Maria Santos', 175.0, 'cash', 3, DateTime.now().subtract(const Duration(minutes: 8)), 'completed'),
    _Txn('TXN-20260423-00046', 'Juan dela Cruz', 450.0, 'gcash', 5, DateTime.now().subtract(const Duration(minutes: 23)), 'completed'),
    _Txn('TXN-20260423-00045', 'Maria Santos', 95.0, 'cash', 2, DateTime.now().subtract(const Duration(minutes: 41)), 'completed'),
    _Txn('TXN-20260423-00044', 'Juan dela Cruz', 680.0, 'card', 4, DateTime.now().subtract(const Duration(hours: 1, minutes: 15)), 'completed'),
    _Txn('TXN-20260423-00043', 'Maria Santos', 120.0, 'maya', 3, DateTime.now().subtract(const Duration(hours: 2)), 'completed'),
    _Txn('TXN-20260423-00042', 'Juan dela Cruz', 340.0, 'cash', 6, DateTime.now().subtract(const Duration(hours: 3)), 'void'),
    _Txn('TXN-20260423-00041', 'Maria Santos', 55.0, 'gcash', 1, DateTime.now().subtract(const Duration(hours: 4)), 'completed'),
    _Txn('TXN-20260422-00030', 'Juan dela Cruz', 890.0, 'card', 8, DateTime.now().subtract(const Duration(hours: 26)), 'completed'),
    _Txn('TXN-20260422-00029', 'Maria Santos', 210.0, 'cash', 4, DateTime.now().subtract(const Duration(hours: 28)), 'completed'),
    _Txn('TXN-20260422-00028', 'Juan dela Cruz', 140.0, 'maya', 2, DateTime.now().subtract(const Duration(hours: 30)), 'completed'),
  ];

  List<_Txn> get _filtered {
    return _all.where((t) {
      if (_filterMethod != 'all' && t.method != _filterMethod) return false;
      return true;
    }).toList();
  }

  double get _totalRevenue => _filtered.where((t) => t.status == 'completed').fold(0.0, (s, t) => s + t.total);
  int get _count => _filtered.where((t) => t.status == 'completed').length;

  @override
  Widget build(BuildContext context) {
    final cur = NumberFormat.currency(locale: 'en_PH', symbol: '₱', decimalDigits: 2);
    final items = _filtered;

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
      body: Column(children: [
        const Divider(height: 1),
        // Summary bar
        Container(
          color: AppColors.surface,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(children: [
            // Period chips
            SizedBox(
              height: 32,
              child: ListView.separated(
                shrinkWrap: true,
                scrollDirection: Axis.horizontal,
                itemCount: _periods.length,
                separatorBuilder: (_, _) => const SizedBox(width: 6),
                itemBuilder: (_, i) => GestureDetector(
                  onTap: () => setState(() => _filterPeriod = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: _filterPeriod == i ? AppColors.primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: _filterPeriod == i ? AppColors.primary : AppColors.border),
                    ),
                    child: Text(_periods[i],
                        style: TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w600,
                          color: _filterPeriod == i ? Colors.white : AppColors.textSecondary,
                        )),
                  ),
                ),
              ),
            ),
            const Spacer(),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(cur.format(_totalRevenue),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.text)),
              Text('$_count sales',
                  style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
            ]),
          ]),
        ),
        const Divider(height: 1),
        // Method filter chips
        if (_filterMethod != 'all')
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(children: [
              const Text('Filter: ', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(_filterMethod.toUpperCase(),
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primary)),
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: () => setState(() => _filterMethod = 'all'),
                    child: const Icon(Icons.close, size: 14, color: AppColors.primary),
                  ),
                ]),
              ),
            ]),
          ),
        // List
        Expanded(
          child: items.isEmpty
              ? const Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.receipt_long_outlined, size: 52, color: AppColors.textMuted),
                    SizedBox(height: 12),
                    Text('No transactions found', style: TextStyle(color: AppColors.textMuted, fontSize: 15)),
                  ]),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (_, i) => _TxnCard(
                    txn: items[i],
                    currency: cur,
                    onTap: () => _showDetail(items[i]),
                  ),
                ),
        ),
      ]),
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
                    Navigator.pop(context);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: sel ? AppColors.primary : AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      m == 'all' ? 'All Methods' : m.toUpperCase(),
                      style: TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w600,
                        color: sel ? Colors.white : AppColors.textSecondary,
                      ),
                    ),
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

  void _showDetail(_Txn txn) {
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
                decoration: BoxDecoration(
                  color: txn.status == 'void' ? AppColors.dangerLight : AppColors.successLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  txn.status == 'void' ? Icons.cancel_outlined : Icons.check_circle_outline_rounded,
                  color: txn.status == 'void' ? AppColors.danger : AppColors.success,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(txn.txn, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.text)),
                Text(DateFormat('MMM d, y  h:mm a').format(txn.time),
                    style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
              ]),
              const Spacer(),
              _StatusBadge(txn.status),
            ]),
            const SizedBox(height: 20),
            _DetailRow('Cashier', txn.cashier),
            _DetailRow('Items', '${txn.itemCount} items'),
            _DetailRow('Payment', txn.method.toUpperCase()),
            _DetailRow('Total', cur.format(txn.total), highlight: true),
            const SizedBox(height: 16),
            if (txn.status == 'completed')
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.print_outlined, size: 18),
                  label: const Text('Print Receipt'),
                ),
              ),
            if (txn.status == 'completed')
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.danger,
                      side: const BorderSide(color: AppColors.danger),
                    ),
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.block_outlined, size: 18),
                    label: const Text('Void Transaction'),
                  ),
                ),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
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
          Text(value,
              style: TextStyle(
                fontSize: highlight ? 16 : 14,
                fontWeight: highlight ? FontWeight.w800 : FontWeight.w600,
                color: highlight ? AppColors.primary : AppColors.text,
              )),
        ]),
      );
}

// ── Data ──────────────────────────────────────────────────────────────────

class _Txn {
  final String txn, cashier, method, status;
  final double total;
  final int itemCount;
  final DateTime time;
  const _Txn(this.txn, this.cashier, this.total, this.method, this.itemCount, this.time, this.status);
}

// ── Widgets ───────────────────────────────────────────────────────────────

class _TxnCard extends StatelessWidget {
  final _Txn txn;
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
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                color: txn.status == 'void' ? AppColors.dangerLight : AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                txn.status == 'void' ? Icons.cancel_outlined : Icons.receipt_outlined,
                size: 22,
                color: txn.status == 'void' ? AppColors.danger : AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text('#${txn.txn.split('-').last}',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.text)),
                  const SizedBox(width: 8),
                  _StatusBadge(txn.status),
                ]),
                const SizedBox(height: 4),
                Text(
                  '${txn.cashier}  •  ${DateFormat('MMM d, h:mm a').format(txn.time)}',
                  style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
              ]),
            ),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(currency.format(txn.total),
                  style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w800,
                    color: txn.status == 'void' ? AppColors.textMuted : AppColors.text,
                    decoration: txn.status == 'void' ? TextDecoration.lineThrough : null,
                  )),
              const SizedBox(height: 5),
              Row(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: _methodColor(txn.method).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(txn.method.toUpperCase(),
                      style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: _methodColor(txn.method))),
                ),
                const SizedBox(width: 6),
                Text('${txn.itemCount} items',
                    style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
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
      decoration: BoxDecoration(
        color: isVoid ? AppColors.dangerLight : AppColors.successLight,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          fontSize: 9, fontWeight: FontWeight.w700,
          color: isVoid ? AppColors.danger : AppColors.success,
        ),
      ),
    );
  }
}
