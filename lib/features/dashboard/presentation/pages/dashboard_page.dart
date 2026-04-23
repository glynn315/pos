import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _period = 0;
  final _periods = ['Today', 'Week', 'Month', 'Year'];

  static const _summaries = [
    _Summary(15750, 6550, 1200, 5350, 47, 335.11),
    _Summary(89320, 37200, 8400, 28800, 267, 334.53),
    _Summary(385600, 158000, 32000, 126000, 1142, 337.65),
    _Summary(4620000, 1890000, 384000, 1506000, 13704, 337.11),
  ];

  static final _sales = [
    _Sale('TXN-20260423-00047', 'Maria Santos', 175.0, 'cash',
        DateTime.now().subtract(const Duration(minutes: 8))),
    _Sale('TXN-20260423-00046', 'Juan dela Cruz', 450.0, 'gcash',
        DateTime.now().subtract(const Duration(minutes: 23))),
    _Sale('TXN-20260423-00045', 'Maria Santos', 95.0, 'cash',
        DateTime.now().subtract(const Duration(minutes: 41))),
    _Sale('TXN-20260423-00044', 'Juan dela Cruz', 680.0, 'card',
        DateTime.now().subtract(const Duration(hours: 1, minutes: 15))),
    _Sale('TXN-20260423-00043', 'Maria Santos', 120.0, 'maya',
        DateTime.now().subtract(const Duration(hours: 2))),
  ];

  static const _alerts = [
    _StockAlert('Coke Zero 500ml', 3, 10),
    _StockAlert('Potato Chips 50g', 5, 15),
    _StockAlert('Mineral Water 1L', 8, 20),
  ];

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final s = _summaries[_period];
    final cur = NumberFormat.currency(locale: 'en_PH', symbol: '₱', decimalDigits: 0);

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true,
            snap: true,
            backgroundColor: AppColors.bg,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            toolbarHeight: 72,
            titleSpacing: 0,
            title: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('$_greeting, Juan! 👋',
                      style: const TextStyle(
                          fontSize: 19, fontWeight: FontWeight.w700,
                          color: AppColors.text, letterSpacing: -0.3)),
                  const SizedBox(height: 2),
                  Text(DateFormat('EEEE, MMMM d, y').format(DateTime.now()),
                      style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                ],
              ),
            ),
            actions: [
              Stack(clipBehavior: Clip.none, children: [
                IconButton(
                  icon: const Icon(Icons.notifications_outlined, color: AppColors.textSecondary),
                  onPressed: () {},
                ),
                Positioned(
                  top: 10, right: 10,
                  child: Container(
                    width: 8, height: 8,
                    decoration: const BoxDecoration(color: AppColors.danger, shape: BoxShape.circle),
                  ),
                ),
              ]),
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.primarySurface,
                  child: const Text('J',
                      style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800, fontSize: 15)),
                ),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 38,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _periods.length,
                      separatorBuilder: (_, _i) => const SizedBox(width: 8),
                      itemBuilder: (_, i) => _PeriodChip(
                        label: _periods[i],
                        selected: _period == i,
                        onTap: () => setState(() => _period = i),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.55,
                    children: [
                      _StatCard(label: 'Revenue', value: cur.format(s.revenue),
                          icon: Icons.payments_rounded, color: AppColors.primary, bg: AppColors.primaryLight,
                          trend: '+12.5%', up: true),
                      _StatCard(label: 'Net Profit', value: cur.format(s.netProfit),
                          icon: Icons.trending_up_rounded, color: AppColors.success, bg: AppColors.successLight,
                          trend: '+8.2%', up: true),
                      _StatCard(label: 'Transactions', value: s.transactions.toString(),
                          icon: Icons.receipt_rounded, color: AppColors.purple, bg: AppColors.purpleLight,
                          trend: '+5.0%', up: true),
                      _StatCard(label: 'Avg. Sale', value: cur.format(s.avgSale),
                          icon: Icons.show_chart_rounded, color: AppColors.warning, bg: AppColors.warningLight,
                          trend: '-1.3%', up: false),
                    ],
                  ),
                  const SizedBox(height: 22),
                  const _SectionTitle('Quick Actions'),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(child: _QuickAction(icon: Icons.point_of_sale_rounded, label: 'New Sale', color: AppColors.primary, onTap: () {})),
                    const SizedBox(width: 10),
                    Expanded(child: _QuickAction(icon: Icons.add_box_rounded, label: 'Add Product', color: AppColors.success, onTap: () {})),
                    const SizedBox(width: 10),
                    Expanded(child: _QuickAction(icon: Icons.receipt_long_rounded, label: 'Expense', color: AppColors.warning, onTap: () {})),
                  ]),
                  const SizedBox(height: 22),
                  Row(children: [
                    const _SectionTitle('Low Stock Alerts'),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                          color: AppColors.dangerLight, borderRadius: BorderRadius.circular(10)),
                      child: Text('${_alerts.length} items',
                          style: const TextStyle(
                              fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.danger)),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.dangerLight,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.dangerSurface),
                    ),
                    child: Column(
                      children: _alerts.asMap().entries.map((e) {
                        final last = e.key == _alerts.length - 1;
                        return Column(children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            child: Row(children: [
                              Container(
                                width: 8, height: 8,
                                decoration: const BoxDecoration(
                                    color: AppColors.danger, shape: BoxShape.circle),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(e.value.name,
                                    style: const TextStyle(
                                        fontSize: 13, fontWeight: FontWeight.w500,
                                        color: AppColors.text)),
                              ),
                              RichText(
                                text: TextSpan(children: [
                                  TextSpan(
                                    text: '${e.value.qty}',
                                    style: const TextStyle(
                                        fontSize: 13, fontWeight: FontWeight.w700,
                                        color: AppColors.danger),
                                  ),
                                  TextSpan(
                                    text: ' / ${e.value.reorder}',
                                    style: const TextStyle(
                                        fontSize: 13, color: AppColors.textMuted),
                                  ),
                                ]),
                              ),
                            ]),
                          ),
                          if (!last)
                            const Divider(height: 1, indent: 36, color: AppColors.dangerSurface),
                        ]);
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(children: [
                    const _SectionTitle('Recent Sales'),
                    const Spacer(),
                    TextButton(
                        onPressed: () {},
                        child: const Text('See all', style: TextStyle(fontSize: 13))),
                  ]),
                  const SizedBox(height: 10),
                  ..._sales.map((sale) => _SaleRow(sale: sale, currency: cur)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Data ──────────────────────────────────────────────────────────────────

class _Summary {
  final double revenue, grossProfit, expenses, netProfit, avgSale;
  final int transactions;
  const _Summary(this.revenue, this.grossProfit, this.expenses,
      this.netProfit, this.transactions, this.avgSale);
}

class _Sale {
  final String txn, cashier, method;
  final double total;
  final DateTime time;
  const _Sale(this.txn, this.cashier, this.total, this.method, this.time);
}

class _StockAlert {
  final String name;
  final int qty, reorder;
  const _StockAlert(this.name, this.qty, this.reorder);
}

// ── Widgets ───────────────────────────────────────────────────────────────

class _PeriodChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _PeriodChip(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border:
                Border.all(color: selected ? AppColors.primary : AppColors.border),
          ),
          child: Text(label,
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : AppColors.textSecondary)),
        ),
      );
}

class _StatCard extends StatelessWidget {
  final String label, value, trend;
  final IconData icon;
  final Color color, bg;
  final bool up;
  const _StatCard({
    required this.label,
    required this.value,
    required this.trend,
    required this.icon,
    required this.color,
    required this.bg,
    required this.up,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 8,
                offset: const Offset(0, 2)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Container(
                width: 36,
                height: 36,
                decoration:
                    BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, color: color, size: 19),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: up ? AppColors.successLight : AppColors.dangerLight,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(trend,
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: up ? AppColors.success : AppColors.danger)),
              ),
            ]),
            const Spacer(),
            Text(value,
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.text,
                    letterSpacing: -0.3),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
            const SizedBox(height: 3),
            Text(label,
                style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w500)),
          ],
        ),
      );
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QuickAction(
      {required this.icon,
      required this.label,
      required this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: 0.2)),
          ),
          child: Column(children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 6),
            Text(label,
                style: TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w600, color: color),
                textAlign: TextAlign.center),
          ]),
        ),
      );
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);
  @override
  Widget build(BuildContext context) => Text(text,
      style: const TextStyle(
          fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.text));
}

class _SaleRow extends StatelessWidget {
  final _Sale sale;
  final NumberFormat currency;
  const _SaleRow({required this.sale, required this.currency});

  Color _color(String m) {
    switch (m) {
      case 'cash':
        return AppColors.success;
      case 'card':
        return AppColors.primary;
      case 'gcash':
        return const Color(0xFF0066FF);
      case 'maya':
        return const Color(0xFF00C9A7);
      default:
        return AppColors.textSecondary;
    }
  }

  String _ago(DateTime t) {
    final d = DateTime.now().difference(t);
    if (d.inMinutes < 60) return '${d.inMinutes}m ago';
    if (d.inHours < 24) return '${d.inHours}h ago';
    return DateFormat('MMM d').format(t);
  }

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.receipt_outlined,
                size: 20, color: AppColors.textSecondary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('#${sale.txn.split('-').last}',
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.text)),
                  const SizedBox(height: 3),
                  Text(sale.cashier,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textMuted)),
                ]),
          ),
          Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(currency.format(sale.total),
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text)),
                const SizedBox(height: 5),
                Row(mainAxisSize: MainAxisSize.min, children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: _color(sale.method).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(sale.method.toUpperCase(),
                        style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: _color(sale.method))),
                  ),
                  const SizedBox(width: 6),
                  Text(_ago(sale.time),
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.textMuted)),
                ]),
              ]),
        ]),
      );
}
