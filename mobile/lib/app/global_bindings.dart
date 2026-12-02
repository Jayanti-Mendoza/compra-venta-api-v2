import 'package:get/get.dart';

import 'services/auth_service.dart';
import 'services/http_service.dart';
import 'services/token_service.dart';

class GlobalBindings extends Bindings {
  @override
  void dependencies() {
    Get.put<TokenService>(TokenService(), permanent: true);
    Get.put<AuthService>(AuthService(), permanent: true);
    Get.put<HttpService>(HttpService(), permanent: true);
  }
}
