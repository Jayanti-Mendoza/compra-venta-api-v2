import 'package:get/get.dart';

import '../controllers/reviews_controller.dart';

class ReviewsBinding extends Bindings {
  @override
  void dependencies() {
    if (Get.isRegistered<ReviewsController>()) {
      Get.delete<ReviewsController>(force: true);
    }

    Get.put<ReviewsController>(ReviewsController());
  }
}
