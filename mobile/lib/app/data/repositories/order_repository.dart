import '../models/order_model.dart';
import '../providers/order_provider.dart';

class OrderRepository {
  final OrderProvider _orderProvider = OrderProvider();

  Future<List<OrderModel>> getOrders({
    String? status,
    int page = 1,
    int perPage = 20,
  }) async {
    final response = await _orderProvider.getOrders(
      status: status,
      page: page,
      perPage: perPage,
    );

    final data = _extractOrdersList(response);

    return data
        .map(
          (item) => OrderModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }

  Future<OrderModel> getOrderDetail(int id) async {
    final response = await _orderProvider.getOrderDetail(id);

    final order = _extractOrder(response);

    return OrderModel.fromJson(order);
  }

  Future<void> cancelOrder(int id) async {
    await _orderProvider.cancelOrder(id);
  }

  List<dynamic> _extractOrdersList(dynamic response) {
    if (response is Map &&
        response['data'] is Map &&
        response['data']['orders'] is Map &&
        response['data']['orders']['data'] is List) {
      return response['data']['orders']['data'];
    }

    if (response is Map &&
        response['data'] is Map &&
        response['data']['orders'] is List) {
      return response['data']['orders'];
    }

    if (response is Map &&
        response['data'] is Map &&
        response['data']['data'] is List) {
      return response['data']['data'];
    }

    if (response is Map && response['data'] is List) {
      return response['data'];
    }

    if (response is List) {
      return response;
    }

    return [];
  }

  Map<String, dynamic> _extractOrder(dynamic response) {
    if (response is Map &&
        response['data'] is Map &&
        response['data']['order'] is Map) {
      return Map<String, dynamic>.from(response['data']['order']);
    }

    if (response is Map && response['data'] is Map) {
      return Map<String, dynamic>.from(response['data']);
    }

    return {};
  }
}