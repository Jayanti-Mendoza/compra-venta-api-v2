import 'package:get/get.dart';

import '../../../data/models/wishlist_model.dart';
import '../../../data/repositories/wishlist_repository.dart';
import '../../../routes/app_routes.dart';

class WishlistController extends GetxController {
  final WishlistRepository _wishlistRepository = WishlistRepository();

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxList<WishlistModel> wishlist = <WishlistModel>[].obs;

  @override
  void onReady() {
    super.onReady();
    loadWishlist();
  }

  Future<void> loadWishlist() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final result = await _wishlistRepository.getWishlist();

      wishlist.assignAll(result);
    } catch (e) {
      errorMessage.value = e.toString().replaceAll('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> removeProduct(int productId) async {
    try {
      await _wishlistRepository.removeFromWishlist(
        productId: productId,
      );

      wishlist.removeWhere(
        (item) => item.productId == productId || item.product?.id == productId,
      );

      Get.snackbar(
        'Wishlist',
        'Producto eliminado de favoritos.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString().replaceAll('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void goToProductDetail(WishlistModel item) {
    final product = item.product;

    if (product == null || product.slug == null || product.slug!.isEmpty) {
      Get.snackbar(
        'Producto',
        'No se encontró información del producto.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    Get.toNamed(
      AppRoutes.productDetail,
      arguments: {
        'slug': product.slug,
        'product': product,
      },
    );
  }
}