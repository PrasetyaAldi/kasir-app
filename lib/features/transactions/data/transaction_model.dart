class TransactionItem {
  final String id;
  final String transactionId;
  final String? productId;
  final String productName;
  final int price;
  final int quantity;

  const TransactionItem({
    required this.id,
    required this.transactionId,
    this.productId,
    required this.productName,
    required this.price,
    required this.quantity,
  });

  int get subtotal => price * quantity;

  factory TransactionItem.fromJson(Map<String, dynamic> json) =>
      TransactionItem(
        id: json['id'] as String,
        transactionId: json['transaction_id'] as String,
        productId: json['product_id'] as String?,
        productName: json['product_name'] as String,
        price: json['price'] as int,
        quantity: json['quantity'] as int,
      );
}

class TransactionModel {
  final String id;
  final int total;
  final String paymentMethod;
  final String status;
  final DateTime createdAt;
  final List<TransactionItem> items;

  const TransactionModel({
    required this.id,
    required this.total,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
    this.items = const [],
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) =>
      TransactionModel(
        id: json['id'] as String,
        total: json['total'] as int,
        paymentMethod: json['payment_method'] as String,
        status: json['status'] as String,
        createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
        items: (json['transaction_items'] as List? ?? [])
            .map((e) => TransactionItem.fromJson(e))
            .toList(),
      );

  String get dateGroup {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final txDate =
        DateTime(createdAt.year, createdAt.month, createdAt.day);
    if (txDate == today) return 'Hari Ini';
    if (txDate == today.subtract(const Duration(days: 1))) return 'Kemarin';
    return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
  }
}
