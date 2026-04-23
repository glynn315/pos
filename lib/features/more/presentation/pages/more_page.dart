import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../../../auth/presentation/bloc/auth_state.dart';

class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final user = authState is AuthAuthenticated ? authState.user : null;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('More'),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const Divider(height: 1),
            Container(
              color: AppColors.surface,
              padding: const EdgeInsets.all(20),
              child: Row(children: [
                Container(
                  width: 56, height: 56,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF60A5FA), Color(0xFF2563EB)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(
                      user?.initials ?? '?',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(
                      user?.name ?? '—',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.text),
                    ),
                    const SizedBox(height: 3),
                    Row(children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          user?.roleLabel ?? '—',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primary),
                        ),
                      ),
                    ]),
                  ]),
                ),
                IconButton(
                  icon: const Icon(Icons.edit_outlined, color: AppColors.textSecondary, size: 20),
                  onPressed: () {},
                ),
              ]),
            ),
            const Divider(height: 1),
            const SizedBox(height: 16),
            _Section(title: 'Store Management', items: [
              _MenuItem(
                icon: Icons.category_rounded, iconColor: AppColors.primary, iconBg: AppColors.primaryLight,
                label: 'Categories', subtitle: 'Manage product categories',
                onTap: () => Navigator.of(context).pushNamed('/categories'),
              ),
              _MenuItem(
                icon: Icons.people_rounded, iconColor: AppColors.purple, iconBg: AppColors.purpleLight,
                label: 'Employees', subtitle: 'Manage cashiers & managers',
                onTap: () => Navigator.of(context).pushNamed('/employees'),
              ),
              _MenuItem(
                icon: Icons.inventory_rounded, iconColor: AppColors.warning, iconBg: AppColors.warningLight,
                label: 'Inventory', subtitle: 'Stock adjustments & history',
                onTap: () => Navigator.of(context).pushNamed('/inventory'),
              ),
            ]),
            const SizedBox(height: 8),
            _Section(title: 'Finance', items: [
              _MenuItem(
                icon: Icons.receipt_long_rounded, iconColor: AppColors.danger, iconBg: AppColors.dangerLight,
                label: 'Expenses', subtitle: 'Track business expenses',
                onTap: () => Navigator.of(context).pushNamed('/expenses'),
              ),
            ]),
            const SizedBox(height: 8),
            _Section(title: 'Reports', items: [
              _MenuItem(
                icon: Icons.bar_chart_rounded, iconColor: AppColors.success, iconBg: AppColors.successLight,
                label: 'Sales Report', subtitle: 'Revenue & profit analysis',
                onTap: () => Navigator.of(context).pushNamed('/sales'),
              ),
              _MenuItem(
                icon: Icons.pie_chart_rounded, iconColor: AppColors.warning, iconBg: AppColors.warningLight,
                label: 'Expense Report', subtitle: 'Spending breakdown',
                onTap: () {},
              ),
              _MenuItem(
                icon: Icons.star_rounded, iconColor: AppColors.purple, iconBg: AppColors.purpleLight,
                label: 'Top Products', subtitle: 'Best-selling items',
                onTap: () {},
              ),
            ]),
            const SizedBox(height: 8),
            _Section(title: 'Account', items: [
              _MenuItem(
                icon: Icons.store_rounded, iconColor: AppColors.textSecondary, iconBg: AppColors.surfaceVariant,
                label: 'Store Settings', subtitle: 'Branding, colors & info',
                onTap: () {},
              ),
              _MenuItem(
                icon: Icons.lock_outline_rounded, iconColor: AppColors.textSecondary, iconBg: AppColors.surfaceVariant,
                label: 'Change Password', subtitle: 'Update your password',
                onTap: () {},
              ),
              _MenuItem(
                icon: Icons.logout_rounded,
                iconColor: AppColors.danger,
                iconBg: AppColors.dangerLight,
                label: 'Sign Out',
                subtitle: 'Log out of this device',
                onTap: () => _confirmLogout(context),
                showArrow: false,
              ),
            ]),
            const SizedBox(height: 32),
            Text('Baligya POS  •  v1.0.0',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted.withValues(alpha: 0.6))),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Sign Out', style: TextStyle(fontWeight: FontWeight.w700)),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () {
              Navigator.pop(context);
              context.read<AuthCubit>().logout();
              Navigator.of(context).pushNamedAndRemoveUntil('/login', (_) => false);
            },
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<_MenuItem> items;
  const _Section({required this.title, required this.items});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 10),
            child: Text(title,
                style: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w700,
                    color: AppColors.textMuted, letterSpacing: 0.5)),
          ),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: items.asMap().entries.map((e) {
                final last = e.key == items.length - 1;
                return Column(children: [
                  e.value,
                  if (!last) const Divider(height: 1, indent: 62),
                ]);
              }).toList(),
            ),
          ),
        ]),
      );
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor, iconBg;
  final String label, subtitle;
  final VoidCallback onTap;
  final bool showArrow;

  const _MenuItem({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.label,
    required this.subtitle,
    required this.onTap,
    this.showArrow = true,
  });

  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        onTap: onTap,
        leading: Container(
          width: 42, height: 42,
          decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: iconColor, size: 22),
        ),
        title: Text(label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.text)),
        subtitle: Text(subtitle,
            style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
        trailing: showArrow
            ? const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted, size: 20)
            : null,
      );
}
