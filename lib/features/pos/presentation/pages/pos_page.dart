import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';

class PosPage extends StatefulWidget {
  const PosPage({super.key});

  @override
  State<PosPage> createState() => _PosPageState();
}

class _PosPageState extends State<PosPage> {
  final Map<int, _CartItem> _cart = {};
  int _catIndex = 0;
  String _search = '';
  final _searchCtrl = TextEditingController();

  static const _cats = ['All', 'Beverages', 'Food', 'Snacks', 'Others'];

  static const _products = [
    _Prod(1, 'Coca-Cola 500ml', 45.0, 'Beverages', 100, Icons.local_drink_rounded),
    _Prod(2, 'Pepsi 500ml', 45.0, 'Beverages', 80, Icons.local_drink_rounded),
    _Prod(3, 'Mineral Water 1L', 25.0, 'Beverages', 3, Icons.water_drop_rounded),
    _Prod(4, 'Iced Tea 500ml', 35.0, 'Beverages', 45, Icons.local_drink_rounded),
    _Prod(5, 'White Bread Loaf', 55.0, 'Food', 20, Icons.bakery_dining_rounded),
    _Prod(6, 'Fried Rice', 65.0, 'Food', 15, Icons.rice_bowl_rounded),
    _Prod(7, 'Hotdog Sandwich', 45.0, 'Food', 25, Icons.lunch_dining_rounded),
    _Prod(8, 'Instant Noodles', 15.0, 'Food', 60, Icons.ramen_dining_rounded),
    _Prod(9, 'Potato Chips 50g', 35.0, 'Snacks', 5, Icons.cookie_rounded),
    _Prod(10, 'Skyflakes Crackers', 30.0, 'Snacks', 40, Icons.cookie_outlined),
    _Prod(11, 'Choco Pie', 15.0, 'Snacks', 60, Icons.cake_rounded),
    _Prod(12, 'Candy Pack', 25.0, 'Others', 50, Icons.stars_rounded),
    _Prod(13, 'Shampoo Sachet', 15.0, 'Others', 80, Icons.water_rounded),
    _Prod(14, 'Toothpaste 50g', 35.0, 'Others', 30, Icons.clean_hands_rounded),
  ];

  List<_Prod> get _filtered {
    return _products.where((p) {
      final catOk = _catIndex == 0 || p.category == _cats[_catIndex];
      final searchOk = _search.isEmpty || p.name.toLowerCase().contains(_search.toLowerCase());
      return catOk && searchOk;
    }).toList();
  }

  int get _cartCount => _cart.values.fold(0, (s, i) => s + i.qty);
  double get _cartTotal => _cart.values.fold(0.0, (s, i) => s + i.subtotal);

  void _add(_Prod p) => setState(() {
        _cart[p.id] = _cart.containsKey(p.id)
            ? _cart[p.id]!.copyWith(qty: _cart[p.id]!.qty + 1)
            : _CartItem(p, 1);
      });

  void _remove(int id) => setState(() {
        if (!_cart.containsKey(id)) return;
        final q = _cart[id]!.qty;
        if (q <= 1) _cart.remove(id);
        else _cart[id] = _cart[id]!.copyWith(qty: q - 1);
      });

  void _clear() => setState(() => _cart.clear());

  void _openCart() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CartSheet(
        cart: _cart, onAdd: _add, onRemove: _remove, onClear: _clear,
        onCheckout: () {
          Navigator.pop(context);
          _openCheckout();
        },
      ),
    );
  }

  void _openCheckout() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CheckoutSheet(
        cart: _cart,
        onComplete: (method) {
          Navigator.pop(context);
          _clear();
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Sale processed! Payment: ${method.toUpperCase()}'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            margin: const EdgeInsets.all(12),
          ));
        },
      ),
    );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 720;
    final cur = NumberFormat.currency(locale: 'en_PH', symbol: '₱', decimalDigits: 0);

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        titleSpacing: 12,
        title: _SearchBar(
          controller: _searchCtrl,
          onChanged: (v) => setState(() => _search = v),
          onClear: () { _searchCtrl.clear(); setState(() => _search = ''); },
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                IconButton(
                  icon: const Icon(Icons.shopping_cart_outlined),
                  onPressed: _cartCount > 0 ? _openCart : null,
                  color: _cartCount > 0 ? AppColors.text : AppColors.textMuted,
                ),
                if (_cartCount > 0)
                  Positioned(
                    top: 6, right: 6,
                    child: Container(
                      width: 18, height: 18,
                      decoration: const BoxDecoration(color: AppColors.danger, shape: BoxShape.circle),
                      child: Center(
                        child: Text(
                          _cartCount > 9 ? '9+' : '$_cartCount',
                          style: const TextStyle(fontSize: 9, color: Colors.white, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Category bar
          Container(
            color: AppColors.surface,
            child: Column(children: [
              const Divider(height: 1),
              SizedBox(
                height: 50,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  itemCount: _cats.length,
                  itemBuilder: (_, i) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _CatChip(
                      label: _cats[i],
                      selected: _catIndex == i,
                      onTap: () => setState(() => _catIndex = i),
                    ),
                  ),
                ),
              ),
            ]),
          ),
          Expanded(
            child: wide
                ? Row(children: [
                    Expanded(flex: 6, child: _ProductGrid(products: _filtered, cart: _cart, onAdd: _add, onRemove: _remove, currency: cur)),
                    Container(width: 1, color: AppColors.border),
                    SizedBox(
                      width: 300,
                      child: _SideCart(cart: _cart, onAdd: _add, onRemove: _remove, onClear: _clear, onCheckout: _openCheckout),
                    ),
                  ])
                : _ProductGrid(products: _filtered, cart: _cart, onAdd: _add, onRemove: _remove, currency: cur),
          ),
          if (!wide && _cartCount > 0)
            _CartBar(count: _cartCount, total: _cartTotal, currency: cur, onTap: _openCart),
        ],
      ),
    );
  }
}

// ── Data ──────────────────────────────────────────────────────────────────

class _Prod {
  final int id, stock;
  final String name, category;
  final double price;
  final IconData icon;
  const _Prod(this.id, this.name, this.price, this.category, this.stock, this.icon);
}

class _CartItem {
  final _Prod product;
  final int qty;
  const _CartItem(this.product, this.qty);
  double get subtotal => product.price * qty;
  _CartItem copyWith({int? qty}) => _CartItem(product, qty ?? this.qty);
}

// ── Widgets ───────────────────────────────────────────────────────────────

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  const _SearchBar({required this.controller, required this.onChanged, required this.onClear});

  @override
  Widget build(BuildContext context) => Container(
        height: 40,
        decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(10)),
        child: TextField(
          controller: controller,
          onChanged: onChanged,
          decoration: InputDecoration(
            border: InputBorder.none,
            hintText: 'Search products…',
            hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 14),
            prefixIcon: const Icon(Icons.search, color: AppColors.textMuted, size: 20),
            suffixIcon: controller.text.isNotEmpty
                ? IconButton(icon: const Icon(Icons.clear, size: 18, color: AppColors.textMuted), onPressed: onClear)
                : null,
            contentPadding: const EdgeInsets.symmetric(vertical: 10),
            filled: false,
          ),
        ),
      );
}

class _CatChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _CatChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: selected ? AppColors.primary : AppColors.border),
          ),
          child: Center(
            child: Text(label,
                style: TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : AppColors.textSecondary)),
          ),
        ),
      );
}

class _ProductGrid extends StatelessWidget {
  final List<_Prod> products;
  final Map<int, _CartItem> cart;
  final void Function(_Prod) onAdd;
  final void Function(int) onRemove;
  final NumberFormat currency;
  const _ProductGrid({required this.products, required this.cart, required this.onAdd, required this.onRemove, required this.currency});

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return const Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.search_off_rounded, size: 48, color: AppColors.textMuted),
          SizedBox(height: 12),
          Text('No products found', style: TextStyle(color: AppColors.textMuted, fontSize: 15)),
        ]),
      );
    }
    return LayoutBuilder(builder: (_, c) {
      final cols = c.maxWidth > 500 ? 3 : 2;
      return GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 0.82,
        ),
        itemCount: products.length,
        itemBuilder: (_, i) {
          final p = products[i];
          return _ProductCard(
            product: p,
            cartQty: cart[p.id]?.qty ?? 0,
            onAdd: () => onAdd(p),
            onRemove: () => onRemove(p.id),
            currency: currency,
          );
        },
      );
    });
  }
}

class _ProductCard extends StatelessWidget {
  final _Prod product;
  final int cartQty;
  final VoidCallback onAdd, onRemove;
  final NumberFormat currency;
  const _ProductCard({required this.product, required this.cartQty, required this.onAdd, required this.onRemove, required this.currency});

  @override
  Widget build(BuildContext context) {
    final isLow = product.stock > 0 && product.stock <= 10;
    final isOut = product.stock == 0;
    final inCart = cartQty > 0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: isOut ? AppColors.surfaceVariant : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: inCart ? AppColors.primary : AppColors.border,
          width: inCart ? 1.5 : 1,
        ),
        boxShadow: inCart
            ? [BoxShadow(color: AppColors.primary.withValues(alpha: 0.12), blurRadius: 10, offset: const Offset(0, 3))]
            : null,
      ),
      padding: const EdgeInsets.all(12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Top badges
        Row(children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(4)),
              child: Text(product.category,
                  style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: AppColors.primary),
                  overflow: TextOverflow.ellipsis),
            ),
          ),
          if (isLow) ...[
            const SizedBox(width: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(color: AppColors.warningLight, borderRadius: BorderRadius.circular(4)),
              child: Text('${product.stock}', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: AppColors.warning)),
            ),
          ],
          if (isOut) ...[
            const SizedBox(width: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(color: AppColors.dangerLight, borderRadius: BorderRadius.circular(4)),
              child: const Text('OUT', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: AppColors.danger)),
            ),
          ],
        ]),
        const Spacer(),
        // Icon
        Center(
          child: Container(
            width: 52, height: 52,
            decoration: BoxDecoration(
              color: inCart ? AppColors.primarySurface : AppColors.primaryLight,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(product.icon, color: AppColors.primary, size: 26),
          ),
        ),
        const Spacer(),
        Text(product.name,
            style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w600,
                color: isOut ? AppColors.textMuted : AppColors.text),
            maxLines: 2, overflow: TextOverflow.ellipsis),
        const SizedBox(height: 8),
        Row(children: [
          Text(currency.format(product.price),
              style: TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w800,
                  color: isOut ? AppColors.textMuted : AppColors.primary)),
          const Spacer(),
          if (!isOut)
            cartQty == 0
                ? GestureDetector(
                    onTap: onAdd,
                    child: Container(
                      width: 30, height: 30,
                      decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(9)),
                      child: const Icon(Icons.add, color: Colors.white, size: 18),
                    ),
                  )
                : Row(mainAxisSize: MainAxisSize.min, children: [
                    _QtyBtn(icon: Icons.remove, onTap: onRemove, filled: false),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Text('$cartQty',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.text)),
                    ),
                    _QtyBtn(icon: Icons.add, onTap: onAdd, filled: true),
                  ]),
        ]),
      ]),
    );
  }
}

class _QtyBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool filled;
  const _QtyBtn({required this.icon, required this.onTap, required this.filled});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 26, height: 26,
          decoration: BoxDecoration(
            color: filled ? AppColors.primary : AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(7),
          ),
          child: Icon(icon, size: 14, color: filled ? Colors.white : AppColors.textSecondary),
        ),
      );
}

class _CartBar extends StatelessWidget {
  final int count;
  final double total;
  final NumberFormat currency;
  final VoidCallback onTap;
  const _CartBar({required this.count, required this.total, required this.currency, required this.onTap});

  @override
  Widget build(BuildContext context) => SafeArea(
        top: false,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.4), blurRadius: 14, offset: const Offset(0, 4))],
            ),
            child: Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20)),
                child: Text('$count item${count > 1 ? 's' : ''}',
                    style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
              ),
              const SizedBox(width: 12),
              const Text('View Cart', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
              const Spacer(),
              Text(currency.format(total),
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 20),
            ]),
          ),
        ),
      );
}

class _CartSheet extends StatelessWidget {
  final Map<int, _CartItem> cart;
  final void Function(_Prod) onAdd;
  final void Function(int) onRemove;
  final VoidCallback onClear, onCheckout;
  const _CartSheet({required this.cart, required this.onAdd, required this.onRemove, required this.onClear, required this.onCheckout});

  @override
  Widget build(BuildContext context) {
    final cur = NumberFormat.currency(locale: 'en_PH', symbol: '₱', decimalDigits: 2);
    final total = cart.values.fold(0.0, (s, i) => s + i.subtotal);
    final items = cart.values.toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, ctrl) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        child: Column(children: [
          _SheetHandle(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 8, 8),
            child: Row(children: [
              Text('Your Cart', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.text)),
              if (items.isNotEmpty) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(10)),
                  child: Text('${items.length}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                ),
              ],
              const Spacer(),
              if (items.isNotEmpty)
                TextButton(
                  onPressed: () { onClear(); Navigator.pop(context); },
                  child: const Text('Clear all', style: TextStyle(color: AppColors.danger, fontSize: 13)),
                ),
              IconButton(icon: const Icon(Icons.close, color: AppColors.textSecondary, size: 22), onPressed: () => Navigator.pop(context)),
            ]),
          ),
          const Divider(height: 1),
          Expanded(
            child: items.isEmpty
                ? const Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.shopping_cart_outlined, size: 52, color: AppColors.textMuted),
                      SizedBox(height: 12),
                      Text('Cart is empty', style: TextStyle(color: AppColors.textMuted, fontSize: 15)),
                    ]),
                  )
                : ListView.builder(
                    controller: ctrl,
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    itemBuilder: (_, i) => _CartRow(item: items[i], onAdd: () => onAdd(items[i].product), onRemove: () => onRemove(items[i].product.id), currency: cur),
                  ),
          ),
          if (items.isNotEmpty)
            _CartFooter(total: total, currency: cur, onCheckout: onCheckout),
        ]),
      ),
    );
  }
}

class _SideCart extends StatelessWidget {
  final Map<int, _CartItem> cart;
  final void Function(_Prod) onAdd;
  final void Function(int) onRemove;
  final VoidCallback onClear, onCheckout;
  const _SideCart({required this.cart, required this.onAdd, required this.onRemove, required this.onClear, required this.onCheckout});

  @override
  Widget build(BuildContext context) {
    final cur = NumberFormat.currency(locale: 'en_PH', symbol: '₱', decimalDigits: 2);
    final total = cart.values.fold(0.0, (s, i) => s + i.subtotal);
    final items = cart.values.toList();

    return Container(
      color: AppColors.surface,
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            const Text('Cart', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.text)),
            if (items.isNotEmpty) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(10)),
                child: Text('${items.length}', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
              ),
            ],
            const Spacer(),
            if (items.isNotEmpty)
              TextButton(onPressed: onClear, child: const Text('Clear', style: TextStyle(fontSize: 12, color: AppColors.danger))),
          ]),
        ),
        const Divider(height: 1),
        Expanded(
          child: items.isEmpty
              ? const Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.shopping_cart_outlined, size: 42, color: AppColors.textMuted),
                    SizedBox(height: 10),
                    Text('Cart is empty', style: TextStyle(color: AppColors.textMuted, fontSize: 14)),
                  ]),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: items.length,
                  itemBuilder: (_, i) => _CartRow(item: items[i], onAdd: () => onAdd(items[i].product), onRemove: () => onRemove(items[i].product.id), currency: cur),
                ),
        ),
        if (items.isNotEmpty) _CartFooter(total: total, currency: cur, onCheckout: onCheckout),
      ]),
    );
  }
}

class _CartFooter extends StatelessWidget {
  final double total;
  final NumberFormat currency;
  final VoidCallback onCheckout;
  const _CartFooter({required this.total, required this.currency, required this.onCheckout});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.border))),
        child: Column(children: [
          _TotalLine('Subtotal', currency.format(total)),
          const SizedBox(height: 4),
          _TotalLine('Tax', currency.format(0)),
          const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Divider()),
          _TotalLine('Total', currency.format(total), bold: true),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity, height: 50,
            child: ElevatedButton.icon(
              onPressed: onCheckout,
              icon: const Icon(Icons.payment_rounded, size: 18),
              label: const Text('Checkout'),
            ),
          ),
        ]),
      );
}

class _CartRow extends StatelessWidget {
  final _CartItem item;
  final VoidCallback onAdd, onRemove;
  final NumberFormat currency;
  const _CartRow({required this.item, required this.onAdd, required this.onRemove, required this.currency});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(10)),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item.product.name,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.text),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(currency.format(item.product.price),
                  style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
            ]),
          ),
          Row(children: [
            _SmallBtn(icon: Icons.remove, onTap: onRemove, primary: false),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text('${item.qty}',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.text)),
            ),
            _SmallBtn(icon: Icons.add, onTap: onAdd, primary: true),
            const SizedBox(width: 10),
            Text(currency.format(item.subtotal),
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.text)),
          ]),
        ]),
      );
}

class _SmallBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool primary;
  const _SmallBtn({required this.icon, required this.onTap, required this.primary});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 28, height: 28,
          decoration: BoxDecoration(
            color: primary ? AppColors.primary : AppColors.surface,
            borderRadius: BorderRadius.circular(8),
            border: primary ? null : Border.all(color: AppColors.border),
          ),
          child: Icon(icon, size: 14, color: primary ? Colors.white : AppColors.textSecondary),
        ),
      );
}

class _TotalLine extends StatelessWidget {
  final String label, value;
  final bool bold;
  const _TotalLine(this.label, this.value, {this.bold = false});

  @override
  Widget build(BuildContext context) => Row(children: [
        Text(label,
            style: TextStyle(fontSize: bold ? 15 : 13, fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
                color: bold ? AppColors.text : AppColors.textSecondary)),
        const Spacer(),
        Text(value,
            style: TextStyle(fontSize: bold ? 16 : 13, fontWeight: FontWeight.w700,
                color: bold ? AppColors.primary : AppColors.text)),
      ]);
}

class _SheetHandle extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Center(
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 10),
          width: 36, height: 4,
          decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
        ),
      );
}

// ── Checkout ──────────────────────────────────────────────────────────────

class _CheckoutSheet extends StatefulWidget {
  final Map<int, _CartItem> cart;
  final void Function(String method) onComplete;
  const _CheckoutSheet({required this.cart, required this.onComplete});

  @override
  State<_CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends State<_CheckoutSheet> {
  int _methodIdx = 0;
  final _amtCtrl = TextEditingController();
  bool _processing = false;

  static const _methods = [
    ('Cash', Icons.payments_rounded, Color(0xFF16A34A)),
    ('Card', Icons.credit_card_rounded, Color(0xFF2563EB)),
    ('GCash', Icons.phone_android_rounded, Color(0xFF0066FF)),
    ('Maya', Icons.account_balance_wallet_rounded, Color(0xFF00B4A0)),
  ];

  double get _total => widget.cart.values.fold(0.0, (s, i) => s + i.subtotal);
  double get _paid => double.tryParse(_amtCtrl.text) ?? 0;
  double get _change => _paid - _total;
  bool get _isCash => _methodIdx == 0;

  @override
  void initState() {
    super.initState();
    _amtCtrl.text = _total.toStringAsFixed(2);
    _amtCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _amtCtrl.dispose();
    super.dispose();
  }

  Future<void> _process() async {
    if (_isCash && _paid < _total) return;
    setState(() => _processing = true);
    await Future.delayed(const Duration(milliseconds: 1200));
    if (mounted) widget.onComplete(_methods[_methodIdx].$1.toLowerCase());
  }

  @override
  Widget build(BuildContext context) {
    final cur = NumberFormat.currency(locale: 'en_PH', symbol: '₱', decimalDigits: 2);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.9,
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        child: Column(children: [
          _SheetHandle(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 8, 12),
            child: Row(children: [
              const Text('Checkout', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.text)),
              const Spacer(),
              IconButton(icon: const Icon(Icons.close, color: AppColors.textSecondary), onPressed: () => Navigator.pop(context)),
            ]),
          ),
          const Divider(height: 1),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                // Order summary
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(children: [
                    ...widget.cart.values.map((item) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          child: Row(children: [
                            Expanded(child: Text('${item.product.name}  ×${item.qty}',
                                style: const TextStyle(fontSize: 13, color: AppColors.text))),
                            Text(cur.format(item.subtotal),
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.text)),
                          ]),
                        )),
                    const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Divider()),
                    Row(children: [
                      const Text('Total', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.text)),
                      const Spacer(),
                      Text(cur.format(_total),
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.primary)),
                    ]),
                  ]),
                ),
                const SizedBox(height: 22),
                const Text('Payment Method',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.text)),
                const SizedBox(height: 12),
                Row(
                  children: _methods.asMap().entries.map((e) {
                    final sel = _methodIdx == e.key;
                    final m = e.value;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _methodIdx = e.key),
                        child: Container(
                          margin: EdgeInsets.only(right: e.key < _methods.length - 1 ? 8 : 0),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: sel ? m.$3.withValues(alpha: 0.1) : AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: sel ? m.$3 : Colors.transparent, width: 1.5),
                          ),
                          child: Column(children: [
                            Icon(m.$2, size: 22, color: sel ? m.$3 : AppColors.textMuted),
                            const SizedBox(height: 5),
                            Text(m.$1,
                                style: TextStyle(
                                    fontSize: 11, fontWeight: FontWeight.w600,
                                    color: sel ? m.$3 : AppColors.textMuted)),
                          ]),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                if (_isCash) ...[
                  const SizedBox(height: 22),
                  const Text('Amount Paid',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.text)),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _amtCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.text),
                    decoration: const InputDecoration(
                      prefixText: '₱ ',
                      prefixStyle: TextStyle(fontSize: 20, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                    ),
                  ),
                  if (_paid >= _total) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.successLight,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.successSurface),
                      ),
                      child: Row(children: [
                        const Icon(Icons.calculate_outlined, color: AppColors.success, size: 22),
                        const SizedBox(width: 10),
                        const Text('Change:', style: TextStyle(fontSize: 14, color: AppColors.text, fontWeight: FontWeight.w500)),
                        const Spacer(),
                        Text(cur.format(_change),
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.success)),
                      ]),
                    ),
                  ],
                ],
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity, height: 52,
              child: ElevatedButton.icon(
                onPressed: (_isCash && _paid < _total) || _processing ? null : _process,
                icon: _processing
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                    : const Icon(Icons.check_circle_outline_rounded, size: 20),
                label: Text(_processing ? 'Processing…' : 'Confirm Payment'),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
