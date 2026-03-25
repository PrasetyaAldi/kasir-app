import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/qr_scanner_dialog.dart';
import '../../data/product_model.dart';
import '../../providers/products_provider.dart';

class ProductsScreen extends ConsumerStatefulWidget {
  const ProductsScreen({super.key});

  @override
  ConsumerState<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends ConsumerState<ProductsScreen> {
  final _nameCtrl = TextEditingController();
  final _buyCtrl = TextEditingController();
  final _sellCtrl = TextEditingController();
  final _stockCtrl = TextEditingController();
  final _barcodeCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _buyCtrl.dispose();
    _sellCtrl.dispose();
    _stockCtrl.dispose();
    _barcodeCtrl.dispose();
    super.dispose();
  }

  Future<void> _scanBarcode() async {
    final result = await showQrScanner(context);
    if (result == null || !mounted) return;

    // Try to find product with this barcode in DB
    final existing =
        await ref.read(productsProvider.notifier).findByBarcode(result);

    if (!mounted) return;
    if (existing != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Produk ditemukan: ${existing.name}'),
        backgroundColor: AppColors.secondary,
      ));
    } else {
      _barcodeCtrl.text = result;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Barcode baru — lengkapi form untuk menyimpan'),
      ));
    }
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref.read(productsProvider.notifier).addProduct(
            name: _nameCtrl.text.trim(),
            buyPrice:
                int.tryParse(_buyCtrl.text.replaceAll('.', '')) ?? 0,
            sellPrice:
                int.tryParse(_sellCtrl.text.replaceAll('.', '')) ?? 0,
            stock: int.tryParse(_stockCtrl.text) ?? 0,
            barcode: _barcodeCtrl.text.trim().isEmpty
                ? null
                : _barcodeCtrl.text.trim(),
          );
      _nameCtrl.clear();
      _buyCtrl.clear();
      _sellCtrl.clear();
      _stockCtrl.clear();
      _barcodeCtrl.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Barang berhasil disimpan'),
          backgroundColor: AppColors.secondary,
        ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Gagal menyimpan: $e'),
          backgroundColor: AppColors.error,
        ));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsProvider);
    final idr = NumberFormat.currency(
        locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Manajemen Barang'),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.onSurface,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_outlined),
            onPressed: () =>
                ref.read(productsProvider.notifier).refresh(),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          // Add product form
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2)),
                ],
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Detail Barang Baru',
                        style: AppTextStyles.titleMedium
                            .copyWith(color: AppColors.onSurface)),
                    const SizedBox(height: 16),
                    // Scan barcode
                    OutlinedButton.icon(
                      onPressed: _scanBarcode,
                      icon: const Icon(Icons.qr_code_scanner_outlined,
                          size: 18),
                      label: const Text('Scan Barcode'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                        minimumSize: const Size(double.infinity, 44),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _FormField(
                      controller: _barcodeCtrl,
                      label: 'Barcode (opsional)',
                      hint: 'Kosongkan jika tidak ada',
                    ),
                    const SizedBox(height: 10),
                    _FormField(
                      controller: _nameCtrl,
                      label: 'Nama Barang',
                      hint: 'Masukkan nama barang',
                      validator: (v) =>
                          (v == null || v.isEmpty) ? 'Wajib diisi' : null,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _FormField(
                            controller: _buyCtrl,
                            label: 'Harga Beli',
                            hint: '0',
                            prefix: 'Rp ',
                            keyboardType: TextInputType.number,
                            validator: (v) =>
                                (v == null || v.isEmpty)
                                    ? 'Wajib diisi'
                                    : null,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _FormField(
                            controller: _sellCtrl,
                            label: 'Harga Jual',
                            hint: '0',
                            prefix: 'Rp ',
                            keyboardType: TextInputType.number,
                            validator: (v) =>
                                (v == null || v.isEmpty)
                                    ? 'Wajib diisi'
                                    : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _FormField(
                      controller: _stockCtrl,
                      label: 'Stok',
                      hint: '0',
                      keyboardType: TextInputType.number,
                      validator: (v) =>
                          (v == null || v.isEmpty) ? 'Wajib diisi' : null,
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _saving ? null : _saveProduct,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding:
                              const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        child: _saving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2),
                              )
                            : const Text('Simpan Barang',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Inventory list
          SliverToBoxAdapter(
            child: productsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => Padding(
                padding: const EdgeInsets.all(16),
                child: Text('Error: $e',
                    style:
                        const TextStyle(color: AppColors.error)),
              ),
              data: (products) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Daftar Inventaris',
                            style: AppTextStyles.titleMedium
                                .copyWith(color: AppColors.onSurface)),
                        Text('${products.length} item',
                            style: const TextStyle(
                                color: AppColors.onSurfaceVariant,
                                fontSize: 13)),
                      ],
                    ),
                  ),
                  if (products.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(
                        child: Text('Belum ada produk',
                            style: TextStyle(
                                color: AppColors.onSurfaceVariant)),
                      ),
                    )
                  else
                    ...products.map((p) =>
                        _InventoryCard(product: p, idr: idr, ref: ref)),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}

class _FormField extends StatelessWidget {
  const _FormField({
    required this.controller,
    required this.label,
    required this.hint,
    this.prefix,
    this.keyboardType,
    this.validator,
  });

  final TextEditingController controller;
  final String label, hint;
  final String? prefix;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixText: prefix,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        isDense: true,
      ),
    );
  }
}

class _InventoryCard extends StatelessWidget {
  const _InventoryCard(
      {required this.product, required this.idr, required this.ref});
  final Product product;
  final NumberFormat idr;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: product.isLowStock
                  ? AppColors.error.withValues(alpha: 0.1)
                  : AppColors.primaryContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.inventory_2_outlined,
              color: product.isLowStock
                  ? AppColors.error
                  : AppColors.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(product.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              color: AppColors.onSurface)),
                    ),
                    if (product.isLowStock)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text('Stok Menipis',
                            style: TextStyle(
                                color: AppColors.error,
                                fontSize: 10,
                                fontWeight: FontWeight.w600)),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text('Beli: ${idr.format(product.buyPrice)}',
                        style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.onSurfaceVariant)),
                    const SizedBox(width: 8),
                    Text('Jual: ${idr.format(product.sellPrice)}',
                        style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w500)),
                  ],
                ),
                if (product.barcode != null)
                  Text('Barcode: ${product.barcode}',
                      style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.onSurfaceVariant)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${product.stock}',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: product.isLowStock
                          ? AppColors.error
                          : AppColors.onSurface)),
              const Text('stok',
                  style: TextStyle(
                      fontSize: 11,
                      color: AppColors.onSurfaceVariant)),
              IconButton(
                icon: const Icon(Icons.delete_outline,
                    size: 18, color: AppColors.error),
                onPressed: () =>
                    ref.read(productsProvider.notifier).deleteProduct(product.id),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
