import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../cart/data/cart_item.dart';
import '../data/transaction_model.dart';

final _supabase = Supabase.instance.client;

class TransactionsNotifier
    extends AsyncNotifier<List<TransactionModel>> {
  @override
  Future<List<TransactionModel>> build() => _fetch();

  Future<List<TransactionModel>> _fetch() async {
    final data = await _supabase
        .from('transactions')
        .select('*, transaction_items(*)')
        .order('created_at', ascending: false)
        .limit(50);
    return (data as List)
        .map((e) => TransactionModel.fromJson(e))
        .toList();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetch);
  }

  Future<void> saveTransaction({
    required List<CartItem> items,
    required int total,
    required String paymentMethod,
  }) async {
    // Insert transaction
    final txData = await _supabase
        .from('transactions')
        .insert({
          'total': total,
          'payment_method': paymentMethod,
          'status': 'Berhasil',
        })
        .select()
        .single();

    final txId = txData['id'] as String;

    // Insert items
    await _supabase.from('transaction_items').insert(
          items
              .map((item) => {
                    'transaction_id': txId,
                    'product_id': item.id,
                    'product_name': item.name,
                    'price': item.price,
                    'quantity': item.quantity,
                  })
              .toList(),
        );

    await refresh();
  }
}

final transactionsProvider =
    AsyncNotifierProvider<TransactionsNotifier, List<TransactionModel>>(
  TransactionsNotifier.new,
);
