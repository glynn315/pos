import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../cubit/inventory_cubit.dart';
import '../cubit/inventory_state.dart';

class InventoryPage extends StatelessWidget {
  const InventoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Inventory'),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded),
            onPressed: () => _showAdjustSheet(context),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: BlocBuilder<InventoryCubit, InventoryState>(
        builder: (context, state) {
          if (state is InventoryLoading || state is InventoryInitial) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primary));
          }
          if (state is InventoryError) {
            return Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.error_outline, size: 48, color: AppColors.danger),
                const SizedBox(height: 12),
                Text(state.message, style: const TextStyle(color: AppColors.textSecondary)),
                const SizedBox(height: 16),
                ElevatedButton(onPressed: () => context.read<InventoryCubit>().loadLogs(), child: const Text('Retry')),
              ]),
            );
          }
          if (state is InventoryLoaded) {
            if (state.logs.isEmpty) {
              return const Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.inventory_outlined, size: 52, color: AppColors.textMuted),
                  SizedBox(height: 12),
                  Text('No inventory logs', style: TextStyle(color: AppColors.textMuted, fontSize: 15)),
                ]),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: state.logs.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (_, i) {
                final log = state.logs[i];
                final color = log.type == 'purchase'
                    ? AppColors.success
                    : log.type == 'return'
                        ? AppColors.primary
                        : AppColors.warning;
                final bg = log.type == 'purchase'
                    ? AppColors.successLight
                    : log.type == 'return'
                        ? AppColors.primaryLight
                        : AppColors.warningLight;

                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(children: [
                    Container(
                      width: 44, height: 44,
                      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
                      child: Icon(Icons.inventory_2_rounded, color: color, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(log.productName, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.text)),
                        const SizedBox(height: 3),
                        Row(children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(4)),
                            child: Text(log.typeLabel, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color)),
                          ),
                          const SizedBox(width: 8),
                          Text(DateFormat('MMM d, h:mm a').format(log.createdAt), style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                        ]),
                        if (log.notes != null && log.notes!.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(log.notes!, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                        ],
                      ]),
                    ),
                    Text('+${log.quantity}', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: color)),
                  ]),
                );
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  void _showAdjustSheet(BuildContext context) {
    final cubit = context.read<InventoryCubit>();
    final productIdCtrl = TextEditingController();
    final qtyCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    String type = 'purchase';
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setState) => Padding(
          padding: EdgeInsets.only(left: 20, right: 20, top: 8, bottom: MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: Form(
            key: formKey,
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Center(child: Container(margin: const EdgeInsets.only(bottom: 16), width: 36, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
              const Text('Stock Adjustment', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.text)),
              const SizedBox(height: 16),
              TextFormField(controller: productIdCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'Product ID', prefixIcon: Icon(Icons.tag, size: 20)), validator: (v) => (v == null || int.tryParse(v) == null) ? 'Enter valid ID' : null),
              const SizedBox(height: 12),
              TextFormField(controller: qtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'Quantity', prefixIcon: Icon(Icons.numbers, size: 20)), validator: (v) => (v == null || int.tryParse(v) == null) ? 'Enter valid quantity' : null),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: type,
                decoration: const InputDecoration(prefixIcon: Icon(Icons.swap_vert_rounded, size: 20)),
                items: ['purchase', 'adjustment', 'return'].map((t) => DropdownMenuItem(value: t, child: Text(t[0].toUpperCase() + t.substring(1)))).toList(),
                onChanged: (v) => setState(() => type = v ?? type),
              ),
              const SizedBox(height: 12),
              TextFormField(controller: notesCtrl, decoration: const InputDecoration(hintText: 'Notes (optional)', prefixIcon: Icon(Icons.notes, size: 20))),
              const SizedBox(height: 20),
              Row(children: [
                Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel'))),
                const SizedBox(width: 12),
                Expanded(flex: 2, child: ElevatedButton(
                  onPressed: () {
                    if (!formKey.currentState!.validate()) return;
                    cubit.adjustStock(
                      productId: int.parse(productIdCtrl.text),
                      quantity: int.parse(qtyCtrl.text),
                      type: type,
                      notes: notesCtrl.text.trim().isEmpty ? null : notesCtrl.text.trim(),
                    );
                    Navigator.pop(ctx);
                  },
                  child: const Text('Adjust Stock'),
                )),
              ]),
            ]),
          ),
        ),
      ),
    );
  }
}
