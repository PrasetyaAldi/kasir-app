class Product {
  final String id;
  final String name;
  final int buyPrice;
  final int sellPrice;
  final int stock;
  final String? barcode;

  const Product({
    required this.id,
    required this.name,
    required this.buyPrice,
    required this.sellPrice,
    required this.stock,
    this.barcode,
  });

  bool get isLowStock => stock < 5;

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'] as String,
        name: json['name'] as String,
        buyPrice: json['buy_price'] as int,
        sellPrice: json['sell_price'] as int,
        stock: json['stock'] as int,
        barcode: json['barcode'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'buy_price': buyPrice,
        'sell_price': sellPrice,
        'stock': stock,
        if (barcode != null) 'barcode': barcode,
      };
}
