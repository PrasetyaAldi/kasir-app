import '../../transactions/data/transaction_model.dart';

class ReportData {
  final int totalRevenue;
  final int transactionCount;
  final String topProduct;
  final int topProductQty;
  final List<TransactionModel> transactions;

  const ReportData({
    required this.totalRevenue,
    required this.transactionCount,
    required this.topProduct,
    required this.topProductQty,
    required this.transactions,
  });

  static const empty = ReportData(
    totalRevenue: 0,
    transactionCount: 0,
    topProduct: '-',
    topProductQty: 0,
    transactions: [],
  );
}
