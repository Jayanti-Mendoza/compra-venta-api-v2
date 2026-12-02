import 'package:get/get.dart';

import '../../services/http_service.dart';

class BrandProvider {
  HttpService get _httpService => Get.find<HttpService>();

  Future<dynamic> getBrands() {
    return _httpService.get('/brands');
  }
}
