import 'package:get/get.dart';

import '../controllers/wishlist_controller.dart';

class WishlistBinding extends Bindings {
  @override
  void dependencies() {
    if (Get.isRegistered<WishlistController>()) {
      Get.delete<WishlistController>(force: true);
    }

    Get.put<WishlistController>(
      WishlistController(),
    );
  }
}