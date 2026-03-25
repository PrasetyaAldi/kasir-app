import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/product_model.dart';

final _supabase = Supabase.instance.client;

class ProductsNotifier extends AsyncNotifier<List<Product>> {
  @override
  Future<List<Product>> build() => _fetch();

  Future<List<Product>> _fetch() async {
    final data = await _supabase
        .from('products')
        .select()
        .order('created_at', ascending: false);
    return (data as List).map((e) => Product.fromJson(e)).toList();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetch);
  }

  Future<void> addProduct({
    required String name,
    required int buyPrice,
    required int sellPrice,
    required int stock,
    String? barcode,
  }) async {
    await _supabase.from('products').insert({
      'name': name,
      'buy_price': buyPrice,
      'sell_price': sellPrice,
      'stock': stock,
      if (barcode != null && barcode.isNotEmpty) 'barcode': barcode,
    });
    await refresh();
  }

  Future<void> updateStock(String id, int newStock) async {
    await _supabase
        .from('products')
        .update({'stock': newStock}).eq('id', id);
    await refresh();
  }

  Future<void> deleteProduct(String id) async {
    await _supabase.from('products').delete().eq('id', id);
    await refresh();
  }

  /// Find product by barcode
  Future<Product?> findByBarcode(String barcode) async {
    final data = await _supabase
        .from('products')
        .select()
        .eq('barcode', barcode)
        .maybeSingle();
    if (data == null) return null;
    return Product.fromJson(data);
  }
}

final productsProvider =
    AsyncNotifierProvider<ProductsNotifier, List<Product>>(
  ProductsNotifier.new,
);
