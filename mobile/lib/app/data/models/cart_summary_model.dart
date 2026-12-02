class CartSummaryModel {
  final int itemsCount;
  final int productsCount;
  final double subtotal;
  final double shipping;
  final double discount;
  final double total;

  CartSummaryModel({
    required this.itemsCount,
    required this.productsCount,
    required this.subtotal,
    required this.shipping,
    required this.discount,
    required this.total,
  });

  factory CartSummaryModel.fromJson(Map<String, dynamic> json) {
    return CartSummaryModel(
      itemsCount: int.tryParse(json['items_count']?.toString() ?? '0') ?? 0,
      productsCount: int.tryParse(json['products_count']?.toString() ?? '0') ?? 0,
      subtotal: double.tryParse(json['subtotal']?.toString() ?? '0') ?? 0,
      shipping: double.tryParse(json['shipping']?.toString() ?? '0') ?? 0,
      discount: double.tryParse(json['discount']?.toString() ?? '0') ?? 0,
      total: double.tryParse(json['total']?.toString() ?? '0') ?? 0,
    );
  }

  factory CartSummaryModel.empty() {
    return CartSummaryModel(
      itemsCount: 0,
      productsCount: 0,
      subtotal: 0,
      shipping: 0,
      discount: 0,
      total: 0,
    );
  }
}