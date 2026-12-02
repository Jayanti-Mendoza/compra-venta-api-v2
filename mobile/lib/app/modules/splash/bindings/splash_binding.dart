import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../controllers/splash_controller.dart';

class SplashBinding extends Bindings {
  @override
  void dependencies() {
    debugPrint('[SplashBinding] dependencies ejecutado');

    Get.put<SplashController>(SplashController());

    debugPrint('[SplashBinding] SplashController registrado con Get.put');
  }
}
