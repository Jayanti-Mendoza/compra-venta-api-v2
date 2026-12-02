import 'cart_item_model.dart';
import 'cart_summary_model.dart';

class CartResponseModel {
  final List<CartItemModel> items;
  final CartSummaryModel summary;

  CartResponseModel({required this.items, required this.summary});

  factory CartResponseModel.fromJson(dynamic response) {
    final data = response is Map && response['data'] is Map
        ? Map<String, dynamic>.from(response['data'])
        : <String, dynamic>{};

    final itemsJson = data['items'] is List
        ? data['items'] as List
        : <dynamic>[];

    final summaryJson = data['summary'] is Map
        ? Map<String, dynamic>.from(data['summary'])
        : <String, dynamic>{};

    return CartResponseModel(
      items: itemsJson
          .map(
            (item) => CartItemModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList(),
      summary: CartSummaryModel.fromJson(summaryJson),
    );
  }
}
