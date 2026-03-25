import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/qr_scanner_dialog.dart';
import '../../../products/providers/products_provider.dart';
import '../../../transactions/providers/transactions_provider.dart';
import '../../data/cart_item.dart';
import '../../providers/cart_provider.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartItems = ref.watch(cartProvider);
    final total = ref.watch(cartTotalProvider);
    final productsAsync = ref.watch(productsProvider);
    final idr = NumberFormat.currency(
        locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Transaksi Baru'),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.onSurface,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner_outlined),
            tooltip: 'Scan Barcode',
            onPressed: () => _scanAndAddProduct(context, ref),
          ),
          if (cartItems.isNotEmpty)
            TextButton(
              onPressed: () => ref.read(cartProvider.notifier).clear(),
              child: const Text('Kosongkan',
                  style: TextStyle(color: AppColors.error)),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: CustomScrollView(
              slivers: [
                // Cart section
                if (cartItems.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: _SectionHeader(
                      title: 'Keranjang Belanja',
                      badge: '${cartItems.length} Item',
                    ),
                  ),
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => _CartItemTile(
                          item: cartItems[index], idr: idr),
                      childCount: cartItems.length,
                    ),
                  ),
                  const SliverToBoxAdapter(
                    child: Divider(height: 1, indent: 16, endIndent: 16),
                  ),
                ],
                // Product catalog from Supabase
                const SliverToBoxAdapter(
                  child: _SectionHeader(title: 'Pilih Produk'),
                ),
                productsAsync.when(
                  loading: () => const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ),
                  error: (e, _) => SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text('Error: $e',
                          style:
                              const TextStyle(color: AppColors.error)),
                    ),
                  ),
                  data: (products) => products.isEmpty
                      ? const SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.all(32),
                            child: Center(
                              child: Text(
                                'Belum ada produk.\nTambah di Manajemen Barang.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    color: AppColors.onSurfaceVariant),
                              ),
                            ),
                          ),
                        )
                      : SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final p = products[index];
                              final cartItem = CartItem(
                                id: p.id,
                                name: p.name,
                                price: p.sellPrice,
                              );
                              return _ProductTile(
                                  product: cartItem, idr: idr);
                            },
                            childCount: products.length,
                          ),
                        ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 16)),
              ],
            ),
          ),
          _PaymentFooter(total: total, idr: idr, cartItems: cartItems),
        ],
      ),
    );
  }

  Future<void> _scanAndAddProduct(
      BuildContext context, WidgetRef ref) async {
    final barcode = await showQrScanner(context);
    if (barcode == null || !context.mounted) return;

    final product =
        await ref.read(productsProvider.notifier).findByBarcode(barcode);

    if (!context.mounted) return;

    if (product == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Produk tidak ditemukan untuk barcode ini'),
        backgroundColor: AppColors.warning,
      ));
      return;
    }

    ref.read(cartProvider.notifier).addItem(
          CartItem(id: product.id, name: product.name, price: product.sellPrice),
        );
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('${product.name} ditambahkan ke keranjang'),
      backgroundColor: AppColors.secondary,
    ));
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.badge});
  final String title;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          Text(title,
              style: AppTextStyles.titleMedium
                  .copyWith(color: AppColors.onSurface)),
          if (badge != null) ...[
            const SizedBox(width: 8),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(badge!,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600)),
            ),
          ],
        ],
      ),
    );
  }
}

class _CartItemTile extends ConsumerWidget {
  const _CartItemTile({required this.item, required this.idr});
  final CartItem item;
  final NumberFormat idr;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(cartProvider.notifier);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 4,
              offset: const Offset(0, 1)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.shopping_bag_outlined,
                color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: AppColors.onSurface)),
                Text(idr.format(item.price),
                    style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 13,
                        fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          Row(
            children: [
              _QtyButton(
                  icon: Icons.remove,
                  onTap: () => notifier.decrement(item.id)),
              Container(
                width: 32,
                alignment: Alignment.center,
                child: Text('${item.quantity}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15)),
              ),
              _QtyButton(
                  icon: Icons.add,
                  onTap: () => notifier.increment(item.id)),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProductTile extends ConsumerWidget {
  const _ProductTile({required this.product, required this.idr});
  final CartItem product;
  final NumberFormat idr;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inCart =
        ref.watch(cartProvider).any((e) => e.id == product.id);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        tileColor: AppColors.surface,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: inCart
                ? AppColors.primaryContainer
                : AppColors.background,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(Icons.shopping_basket_outlined,
              color: inCart
                  ? AppColors.primary
                  : AppColors.onSurfaceVariant,
              size: 20),
        ),
        title: Text(product.name,
            style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14,
                color: AppColors.onSurface)),
        subtitle: Text(idr.format(product.price),
            style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
                fontSize: 13)),
        trailing: GestureDetector(
          onTap: () =>
              ref.read(cartProvider.notifier).addItem(product),
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(8),
            ),
            child:
                const Icon(Icons.add, color: Colors.white, size: 18),
          ),
        ),
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  const _QtyButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: AppColors.primaryContainer,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(icon, size: 16, color: AppColors.primary),
      ),
    );
  }
}

class _PaymentFooter extends ConsumerWidget {
  const _PaymentFooter(
      {required this.total, required this.idr, required this.cartItems});
  final int total;
  final NumberFormat idr;
  final List<CartItem> cartItems;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, -4)),
        ],
      ),
      padding: EdgeInsets.fromLTRB(
          16, 12, 16, MediaQuery.of(context).padding.bottom + 12),
      child: Row(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Total',
                  style: TextStyle(
                      color: AppColors.onSurfaceVariant, fontSize: 12)),
              Text(idr.format(total),
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.onSurface)),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: FilledButton(
              onPressed: cartItems.isEmpty
                  ? null
                  : () => _showPaymentDialog(context, ref),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Bayar',
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  void _showPaymentDialog(BuildContext context, WidgetRef ref) {
    String selectedMethod = 'Tunai';
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Konfirmasi Pembayaran'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Total: ${NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(total)}',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 16),
              const Text('Metode Pembayaran:'),
              const SizedBox(height: 8),
              Row(
                children: ['Tunai', 'QRIS', 'Transfer'].map((method) {
                  final selected = selectedMethod == method;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(method),
                      selected: selected,
                      onSelected: (_) =>
                          setState(() => selectedMethod = method),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Batal')),
            FilledButton(
              onPressed: () async {
                Navigator.pop(ctx);
                await _processPayment(context, ref, selectedMethod);
              },
              child: const Text('Bayar Sekarang'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _processPayment(
      BuildContext context, WidgetRef ref, String method) async {
    try {
      await ref.read(transactionsProvider.notifier).saveTransaction(
            items: cartItems,
            total: total,
            paymentMethod: method,
          );
      ref.read(cartProvider.notifier).clear();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Transaksi berhasil disimpan!'),
          backgroundColor: AppColors.secondary,
        ));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Gagal menyimpan transaksi: $e'),
          backgroundColor: AppColors.error,
        ));
      }
    }
  }
}
