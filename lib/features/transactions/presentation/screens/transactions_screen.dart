import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../data/transaction_model.dart';
import '../../providers/transactions_provider.dart';

enum _FilterPeriod { harian, mingguan }

final _filterProvider =
    StateProvider<_FilterPeriod>((ref) => _FilterPeriod.harian);

class TransactionsScreen extends ConsumerWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(_filterProvider);
    final txAsync = ref.watch(transactionsProvider);
    final idr = NumberFormat.currency(
        locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Riwayat Transaksi'),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.onSurface,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_outlined),
            onPressed: () =>
                ref.read(transactionsProvider.notifier).refresh(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter toggle
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              children: [
                _FilterChip(
                  label: 'Harian',
                  selected: filter == _FilterPeriod.harian,
                  onTap: () => ref
                      .read(_filterProvider.notifier)
                      .state = _FilterPeriod.harian,
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Mingguan',
                  selected: filter == _FilterPeriod.mingguan,
                  onTap: () => ref
                      .read(_filterProvider.notifier)
                      .state = _FilterPeriod.mingguan,
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // Transaction list
          Expanded(
            child: txAsync.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline,
                        size: 48, color: AppColors.error),
                    const SizedBox(height: 8),
                    Text('Error: $e',
                        textAlign: TextAlign.center,
                        style:
                            const TextStyle(color: AppColors.error)),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => ref
                          .read(transactionsProvider.notifier)
                          .refresh(),
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
              data: (transactions) {
                final filtered = _applyFilter(transactions, filter);

                if (filtered.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.receipt_long_outlined,
                            size: 56,
                            color: AppColors.onSurfaceVariant),
                        SizedBox(height: 8),
                        Text('Belum ada transaksi',
                            style: TextStyle(
                                color: AppColors.onSurfaceVariant)),
                      ],
                    ),
                  );
                }

                // Group by date
                final grouped = <String, List<TransactionModel>>{};
                for (final tx in filtered) {
                  grouped.putIfAbsent(tx.dateGroup, () => []).add(tx);
                }

                final totalSuccess = filtered
                    .where((t) => t.status == 'Berhasil')
                    .fold(0, (sum, t) => sum + t.total);

                return Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.only(bottom: 8),
                        children: [
                          for (final entry in grouped.entries) ...[
                            _DateHeader(label: entry.key),
                            for (final tx in entry.value)
                              _TransactionCard(tx: tx, idr: idr),
                          ],
                        ],
                      ),
                    ),
                    _SummaryFooter(
                      total: totalSuccess,
                      count: filtered
                          .where((t) => t.status == 'Berhasil')
                          .length,
                      idr: idr,
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<TransactionModel> _applyFilter(
      List<TransactionModel> all, _FilterPeriod filter) {
    final now = DateTime.now();
    return all.where((tx) {
      if (filter == _FilterPeriod.harian) {
        final today = DateTime(now.year, now.month, now.day);
        final txDate = DateTime(
            tx.createdAt.year, tx.createdAt.month, tx.createdAt.day);
        return txDate == today;
      } else {
        return tx.createdAt
            .isAfter(now.subtract(const Duration(days: 7)));
      }
    }).toList();
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip(
      {required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.background,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? AppColors.primary
                : AppColors.onSurfaceVariant.withValues(alpha: 0.3),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color:
                selected ? Colors.white : AppColors.onSurfaceVariant,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class _DateHeader extends StatelessWidget {
  const _DateHeader({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
      child: Text(label,
          style: AppTextStyles.titleMedium.copyWith(
              color: AppColors.onSurface,
              fontWeight: FontWeight.bold)),
    );
  }
}

class _TransactionCard extends StatelessWidget {
  const _TransactionCard({required this.tx, required this.idr});
  final TransactionModel tx;
  final NumberFormat idr;

  @override
  Widget build(BuildContext context) {
    final isSuccess = tx.status == 'Berhasil';
    final statusColor =
        isSuccess ? AppColors.secondary : AppColors.error;
    final timeStr =
        '${tx.createdAt.hour.toString().padLeft(2, '0')}:${tx.createdAt.minute.toString().padLeft(2, '0')}';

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
              color: isSuccess
                  ? AppColors.secondary.withValues(alpha: 0.1)
                  : AppColors.error.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              isSuccess
                  ? Icons.check_circle_outline
                  : Icons.undo_outlined,
              color: statusColor,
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
                    Text('#${tx.id.substring(0, 8).toUpperCase()}',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: AppColors.onSurface)),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(tx.status,
                          style: TextStyle(
                              color: statusColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  tx.items.isEmpty
                      ? '${tx.items.length} item'
                      : tx.items
                          .map((i) => i.productName)
                          .join(', '),
                  style: const TextStyle(
                      color: AppColors.onSurfaceVariant,
                      fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(Icons.access_time_outlined,
                        size: 12, color: AppColors.onSurfaceVariant),
                    const SizedBox(width: 2),
                    Text(timeStr,
                        style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.onSurfaceVariant)),
                    const SizedBox(width: 8),
                    const Icon(Icons.payments_outlined,
                        size: 12, color: AppColors.onSurfaceVariant),
                    const SizedBox(width: 2),
                    Text(tx.paymentMethod,
                        style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.onSurfaceVariant)),
                  ],
                ),
              ],
            ),
          ),
          Text(
            idr.format(tx.total),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: isSuccess ? AppColors.onSurface : AppColors.error,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryFooter extends StatelessWidget {
  const _SummaryFooter(
      {required this.total, required this.count, required this.idr});
  final int total, count;
  final NumberFormat idr;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, -3)),
        ],
      ),
      padding: EdgeInsets.fromLTRB(
          16, 12, 16, MediaQuery.of(context).padding.bottom + 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('$count transaksi berhasil',
                    style: const TextStyle(
                        color: AppColors.onSurfaceVariant,
                        fontSize: 12)),
                Text(idr.format(total),
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.onSurface)),
              ],
            ),
          ),
          OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.download_outlined, size: 18),
            label: const Text('Unduh Laporan'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            ),
          ),
        ],
      ),
    );
  }
}
