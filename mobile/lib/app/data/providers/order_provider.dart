import 'package:get/get.dart';

import '../../services/http_service.dart';

class OrderProvider {
  HttpService get _httpService => Get.find<HttpService>();

  Future<dynamic> getOrders({
    String? status,
    int page = 1,
    int perPage = 20,
  }) {
    final query = <String, dynamic>{
      'page': page,
      'per_page': perPage,
    };

    if (status != null && status.isNotEmpty) {
      query['status'] = status;
    }

    return _httpService.get(
      '/orders',
      query: query,
    );
  }

  Future<dynamic> getOrderDetail(int id) {
    return _httpService.get('/orders/$id');
  }

  Future<dynamic> cancelOrder(int id) {
    return _httpService.post('/orders/$id/cancel');
  }
}