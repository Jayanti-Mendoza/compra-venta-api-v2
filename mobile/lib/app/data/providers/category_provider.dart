import 'package:get/get.dart';

import '../../services/http_service.dart';

class CategoryProvider {
  HttpService get _httpService => Get.find<HttpService>();

  Future<dynamic> getCategories() {
    return _httpService.get('/categories');
  }
}
