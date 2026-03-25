import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../data/report_data.dart';
import '../../providers/reports_provider.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = ref.watch(reportPeriodProvider);
    final reportAsync = ref.watch(reportsProvider);
    final idr = NumberFormat.currency(
        locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Laporan Penjualan'),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.onSurface,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_outlined),
            onPressed: () => ref.read(reportsProvider.notifier).refresh(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Period filter
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              children: ReportPeriod.values.map((p) {
                final label = switch (p) {
                  ReportPeriod.harian => 'Harian',
                  ReportPeriod.mingguan => 'Mingguan',
                  ReportPeriod.bulanan => 'Bulanan',
                };
                final selected = period == p;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => ref
                        .read(reportPeriodProvider.notifier)
                        .state = p,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.primary
                            : AppColors.background,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: selected
                              ? AppColors.primary
                              : AppColors.onSurfaceVariant
                                  .withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(
                        label,
                        style: TextStyle(
                          color: selected
                              ? Colors.white
                              : AppColors.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const Divider(height: 1),
          // Content
          Expanded(
            child: reportAsync.when(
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
                      onPressed: () =>
                          ref.read(reportsProvider.notifier).refresh(),
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
              data: (report) => _ReportContent(
                report: report,
                idr: idr,
                period: period,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportContent extends StatelessWidget {
  const _ReportContent({
    required this.report,
    required this.idr,
    required this.period,
  });

  final ReportData report;
  final NumberFormat idr;
  final ReportPeriod period;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Summary cards
        _ReportCard(
          title: _periodLabel(period),
          value: idr.format(report.totalRevenue),
          subtitle: '${report.transactionCount} transaksi berhasil',
          icon: Icons.trending_up_outlined,
          color: AppColors.secondary,
        ),
        const SizedBox(height: 12),
        _ReportCard(
          title: 'Produk Terlaris',
          value: report.topProduct,
          subtitle: report.topProductQty > 0
              ? '${report.topProductQty} item terjual'
              : 'Belum ada data',
          icon: Icons.star_outline,
          color: AppColors.warning,
        ),
        const SizedBox(height: 12),
        _ReportCard(
          title: 'Rata-rata per Transaksi',
          value: report.transactionCount > 0
              ? idr.format(report.totalRevenue ~/ report.transactionCount)
              : idr.format(0),
          subtitle: 'Nilai rata-rata transaksi',
          icon: Icons.account_balance_wallet_outlined,
          color: AppColors.primary,
        ),
        const SizedBox(height: 20),

        // Transaction list
        if (report.transactions.isNotEmpty) ...[
          Text('Detail Transaksi',
              style: AppTextStyles.titleMedium
                  .copyWith(color: AppColors.onSurface)),
          const SizedBox(height: 8),
          ...report.transactions.map((tx) {
            final time =
                '${tx.createdAt.day}/${tx.createdAt.month} ${tx.createdAt.hour.toString().padLeft(2, '0')}:${tx.createdAt.minute.toString().padLeft(2, '0')}';
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 10),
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
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '#${tx.id.substring(0, 8).toUpperCase()}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              color: AppColors.onSurface),
                        ),
                        Text(
                          '$time · ${tx.paymentMethod}',
                          style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    idr.format(tx.total),
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: AppColors.onSurface),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 12),
        ] else ...[
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(
              child: Column(
                children: [
                  Icon(Icons.bar_chart_outlined,
                      size: 56, color: AppColors.onSurfaceVariant),
                  SizedBox(height: 8),
                  Text('Belum ada transaksi pada periode ini',
                      style: TextStyle(
                          color: AppColors.onSurfaceVariant)),
                ],
              ),
            ),
          ),
        ],

        // Download button
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: report.transactions.isEmpty
                ? null
                : () => _downloadPdf(context, report, idr, period),
            icon: const Icon(Icons.download_outlined),
            label: const Text('Unduh Laporan PDF'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  String _periodLabel(ReportPeriod p) => switch (p) {
        ReportPeriod.harian => 'Total Penjualan Hari Ini',
        ReportPeriod.mingguan => 'Total Penjualan 7 Hari Terakhir',
        ReportPeriod.bulanan => 'Total Penjualan Bulan Ini',
      };

  Future<void> _downloadPdf(
    BuildContext context,
    ReportData report,
    NumberFormat idr,
    ReportPeriod period,
  ) async {
    final now = DateTime.now();
    final periodStr = switch (period) {
      ReportPeriod.harian =>
        '${now.day}/${now.month}/${now.year}',
      ReportPeriod.mingguan => '7 Hari Terakhir',
      ReportPeriod.bulanan =>
        DateFormat('MMMM yyyy', 'id_ID').format(now),
    };

    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context ctx) => [
          // Header
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Kasir Pintar',
                      style: pw.TextStyle(
                          fontSize: 22,
                          fontWeight: pw.FontWeight.bold)),
                  pw.Text('Laporan Penjualan',
                      style: const pw.TextStyle(fontSize: 14)),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text('Periode: $periodStr',
                      style: const pw.TextStyle(fontSize: 12)),
                  pw.Text(
                      'Dicetak: ${now.day}/${now.month}/${now.year}',
                      style: const pw.TextStyle(fontSize: 12)),
                ],
              ),
            ],
          ),
          pw.Divider(thickness: 2),
          pw.SizedBox(height: 12),

          // Summary
          pw.Text('Ringkasan',
              style: pw.TextStyle(
                  fontSize: 14, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 8),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300),
            children: [
              _pdfRow('Total Penjualan',
                  idr.format(report.totalRevenue), bold: true),
              _pdfRow('Jumlah Transaksi',
                  '${report.transactionCount} transaksi'),
              _pdfRow('Produk Terlaris',
                  '${report.topProduct} (${report.topProductQty} item)'),
              _pdfRow(
                  'Rata-rata per Transaksi',
                  report.transactionCount > 0
                      ? idr.format(report.totalRevenue ~/
                          report.transactionCount)
                      : idr.format(0)),
            ],
          ),
          pw.SizedBox(height: 20),

          // Transaction list
          pw.Text('Detail Transaksi',
              style: pw.TextStyle(
                  fontSize: 14, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 8),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300),
            columnWidths: {
              0: const pw.FlexColumnWidth(2),
              1: const pw.FlexColumnWidth(3),
              2: const pw.FlexColumnWidth(2),
              3: const pw.FlexColumnWidth(2),
            },
            children: [
              // Header row
              pw.TableRow(
                decoration:
                    const pw.BoxDecoration(color: PdfColors.grey200),
                children: ['ID', 'Produk', 'Metode', 'Total']
                    .map((h) => pw.Padding(
                          padding: const pw.EdgeInsets.all(6),
                          child: pw.Text(h,
                              style: pw.TextStyle(
                                  fontWeight: pw.FontWeight.bold,
                                  fontSize: 10)),
                        ))
                    .toList(),
              ),
              // Data rows
              ...report.transactions.map((tx) {
                final itemStr = tx.items.isEmpty
                    ? '-'
                    : tx.items
                        .map((i) => '${i.productName} x${i.quantity}')
                        .join(', ');
                return pw.TableRow(
                  children: [
                    _pdfCell(tx.id.substring(0, 8).toUpperCase()),
                    _pdfCell(itemStr),
                    _pdfCell(tx.paymentMethod),
                    _pdfCell(idr.format(tx.total)),
                  ],
                );
              }),
            ],
          ),
          pw.SizedBox(height: 24),

          // Footer
          pw.Divider(),
          pw.Center(
            child: pw.Text('Dibuat oleh Kasir Pintar',
                style: const pw.TextStyle(
                    color: PdfColors.grey, fontSize: 10)),
          ),
        ],
      ),
    );

    final bytes = await pdf.save();
    final filename =
        'laporan_${periodStr.replaceAll(' ', '_').replaceAll('/', '-')}.pdf';

    await Printing.sharePdf(bytes: bytes, filename: filename);
  }

  pw.TableRow _pdfRow(String label, String value,
      {bool bold = false}) {
    return pw.TableRow(
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.all(6),
          child: pw.Text(label,
              style: pw.TextStyle(
                  fontSize: 10,
                  fontWeight:
                      bold ? pw.FontWeight.bold : pw.FontWeight.normal)),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.all(6),
          child: pw.Text(value,
              style: pw.TextStyle(
                  fontSize: 10,
                  fontWeight:
                      bold ? pw.FontWeight.bold : pw.FontWeight.normal)),
        ),
      ],
    );
  }

  pw.Widget _pdfCell(String text) => pw.Padding(
        padding: const pw.EdgeInsets.all(5),
        child: pw.Text(text,
            style: const pw.TextStyle(fontSize: 9),
            maxLines: 2,
            overflow: pw.TextOverflow.clip),
      );
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  final String title, value, subtitle;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: AppColors.onSurfaceVariant,
                        fontSize: 12)),
                const SizedBox(height: 4),
                Text(value,
                    style: AppTextStyles.titleMedium
                        .copyWith(color: AppColors.onSurface)),
                Text(subtitle,
                    style: const TextStyle(
                        color: AppColors.onSurfaceVariant,
                        fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
