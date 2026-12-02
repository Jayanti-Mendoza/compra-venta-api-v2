import 'package:get/get.dart';

import '../controllers/products_controller.dart';

class ProductsBinding extends Bindings {
  @override
  void dependencies() {
    if (Get.isRegistered<ProductsController>()) {
      Get.delete<ProductsController>(force: true);
    }

    Get.put<ProductsController>(ProductsController());
  }
}
