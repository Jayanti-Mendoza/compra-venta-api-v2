import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../controllers/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    debugPrint('[HomeBinding] dependencies ejecutado');

    Get.put<HomeController>(HomeController());

    debugPrint('[HomeBinding] HomeController registrado');
  }
}
