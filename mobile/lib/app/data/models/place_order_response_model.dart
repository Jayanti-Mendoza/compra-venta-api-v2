import 'order_model.dart';
import 'payment_model.dart';

class PlaceOrderResponseModel {
  final OrderModel? order;
  final PaymentModel? payment;
  final List<int> selectedCartItemIds;

  PlaceOrderResponseModel({
    this.order,
    this.payment,
    required this.selectedCartItemIds,
  });

  factory PlaceOrderResponseModel.fromJson(dynamic response) {
    final data = response is Map && response['data'] is Map
        ? Map<String, dynamic>.from(response['data'])
        : <String, dynamic>{};

    final selectedIds = data['selected_cart_item_ids'] is List
        ? (data['selected_cart_item_ids'] as List)
            .map((item) => int.tryParse(item.toString()) ?? 0)
            .where((item) => item > 0)
            .toList()
        : <int>[];

    return PlaceOrderResponseModel(
      order: data['order'] is Map
          ? OrderModel.fromJson(
              Map<String, dynamic>.from(data['order']),
            )
          : null,
      payment: data['payment'] is Map
          ? PaymentModel.fromJson(
              Map<String, dynamic>.from(data['payment']),
            )
          : null,
      selectedCartItemIds: selectedIds,
    );
  }
}