import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../transactions/data/transaction_model.dart';
import '../data/report_data.dart';

final _supabase = Supabase.instance.client;

enum ReportPeriod { harian, mingguan, bulanan }

final reportPeriodProvider =
    StateProvider<ReportPeriod>((ref) => ReportPeriod.bulanan);

class ReportsNotifier extends AsyncNotifier<ReportData> {
  @override
  Future<ReportData> build() {
    ref.watch(reportPeriodProvider);
    return _fetch();
  }

  Future<ReportData> _fetch() async {
    final period = ref.read(reportPeriodProvider);
    final now = DateTime.now();

    final DateTime since = switch (period) {
      ReportPeriod.harian => DateTime(now.year, now.month, now.day),
      ReportPeriod.mingguan =>
        now.subtract(const Duration(days: 7)),
      ReportPeriod.bulanan => DateTime(now.year, now.month, 1),
    };

    final data = await _supabase
        .from('transactions')
        .select('*, transaction_items(*)')
        .eq('status', 'Berhasil')
        .gte('created_at', since.toIso8601String())
        .order('created_at', ascending: false);

    final transactions =
        (data as List).map((e) => TransactionModel.fromJson(e)).toList();

    final totalRevenue =
        transactions.fold(0, (sum, tx) => sum + tx.total);

    // Hitung produk terlaris
    final itemCounts = <String, int>{};
    for (final tx in transactions) {
      for (final item in tx.items) {
        itemCounts[item.productName] =
            (itemCounts[item.productName] ?? 0) + item.quantity;
      }
    }

    String topProduct = '-';
    int topQty = 0;
    itemCounts.forEach((name, qty) {
      if (qty > topQty) {
        topQty = qty;
        topProduct = name;
      }
    });

    return ReportData(
      totalRevenue: totalRevenue,
      transactionCount: transactions.length,
      topProduct: topProduct,
      topProductQty: topQty,
      transactions: transactions,
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetch);
  }
}

final reportsProvider =
    AsyncNotifierProvider<ReportsNotifier, ReportData>(
  ReportsNotifier.new,
);
