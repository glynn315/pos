import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/product.dart';
import '../bloc/product_bloc.dart';
import '../bloc/product_event.dart';
import '../bloc/product_state.dart';

class ProductPage extends StatefulWidget {
  const ProductPage({super.key});

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  String _search = '';
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Products'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () => _showForm(context),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(children: [
        const Divider(height: 1),
        // Search bar
        Container(
          color: AppColors.surface,
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: TextField(
            controller: _searchCtrl,
            onChanged: (v) => setState(() => _search = v),
            decoration: InputDecoration(
              hintText: 'Search products…',
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              suffixIcon: _search.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () { _searchCtrl.clear(); setState(() => _search = ''); },
                    )
                  : null,
            ),
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: BlocBuilder<ProductBloc, ProductState>(
            builder: (context, state) {
              if (state is ProductLoading) {
                return const Center(child: CircularProgressIndicator(color: AppColors.primary));
              }
              if (state is ProductError) {
                return Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.error_outline, size: 48, color: AppColors.danger),
                    const SizedBox(height: 12),
                    Text(state.message, style: const TextStyle(color: AppColors.textSecondary)),
                  ]),
                );
              }
              if (state is ProductLoaded) {
                final filtered = state.products
                    .where((p) => _search.isEmpty || p.name.toLowerCase().contains(_search.toLowerCase()))
                    .toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.inventory_2_outlined, size: 52, color: AppColors.textMuted),
                      const SizedBox(height: 12),
                      Text(
                        _search.isNotEmpty ? 'No results for "$_search"' : 'No products yet',
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 15),
                      ),
                      if (_search.isEmpty) ...[
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () => _showForm(context),
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('Add First Product'),
                        ),
                      ],
                    ]),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (_, i) => _ProductCard(
                    product: filtered[i],
                    onEdit: () => _showForm(context, product: filtered[i]),
                    onDelete: () => _confirmDelete(context, filtered[i]),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ]),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(context),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  void _showForm(BuildContext context, {Product? product}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => BlocProvider.value(
        value: context.read<ProductBloc>(),
        child: _ProductForm(product: product),
      ),
    );
  }

  void _confirmDelete(BuildContext context, Product p) {
    final bloc = context.read<ProductBloc>();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Product', style: TextStyle(fontWeight: FontWeight.w700)),
        content: Text('Remove "${p.name}" from your catalog?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () {
              bloc.add(DeleteProduct(p.id));
              Navigator.pop(context);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onEdit, onDelete;
  const _ProductCard({required this.product, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final cur = NumberFormat.currency(locale: 'en_PH', symbol: '₱', decimalDigits: 2);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
        leading: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              product.name[0].toUpperCase(),
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.primary),
            ),
          ),
        ),
        title: Text(product.name,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.text)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(cur.format(product.price),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.success)),
        ),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          _ActionBtn(
            icon: Icons.edit_outlined,
            color: AppColors.primary,
            onTap: onEdit,
          ),
          const SizedBox(width: 4),
          _ActionBtn(
            icon: Icons.delete_outline_rounded,
            color: AppColors.danger,
            onTap: onDelete,
          ),
        ]),
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _ActionBtn({required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => IconButton(
        onPressed: onTap,
        icon: Icon(icon, size: 20, color: color),
        style: IconButton.styleFrom(
          backgroundColor: color.withValues(alpha: 0.08),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.all(8),
          minimumSize: const Size(36, 36),
        ),
      );
}

class _ProductForm extends StatefulWidget {
  final Product? product;
  const _ProductForm({this.product});

  @override
  State<_ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends State<_ProductForm> {
  final _key = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _price;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.product?.name ?? '');
    _price = TextEditingController(
        text: widget.product != null ? widget.product!.price.toStringAsFixed(2) : '');
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.product != null;
    return Padding(
      padding: EdgeInsets.only(
        left: 20, right: 20, top: 8,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(bottom: 16),
              width: 36, height: 4,
              decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          Text(isEdit ? 'Edit Product' : 'Add Product',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.text)),
          const SizedBox(height: 20),
          Form(
            key: _key,
            child: Column(children: [
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  hintText: 'Product name',
                  prefixIcon: Icon(Icons.inventory_2_outlined, size: 20),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Name is required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _price,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  hintText: '0.00',
                  prefixIcon: Icon(Icons.payments_outlined, size: 20),
                  prefixText: '₱ ',
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Price is required';
                  if (double.tryParse(v.trim()) == null) return 'Enter a valid price';
                  return null;
                },
              ),
            ]),
          ),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: _submit,
                child: Text(isEdit ? 'Save Changes' : 'Add Product'),
              ),
            ),
          ]),
        ],
      ),
    );
  }

  void _submit() {
    if (!_key.currentState!.validate()) return;
    final name = _name.text.trim();
    final price = double.parse(_price.text.trim());

    if (widget.product != null) {
      context.read<ProductBloc>().add(UpdateProduct(widget.product!.copyWith(name: name, price: price)));
    } else {
      context.read<ProductBloc>().add(AddProduct(name: name, price: price));
    }
    Navigator.pop(context);
  }
}
