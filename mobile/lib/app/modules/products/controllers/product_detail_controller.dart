import 'package:get/get.dart';

import '../../../data/models/product_model.dart';
import '../../../data/models/review_model.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../routes/app_routes.dart';
import '../../../utils/auth_helper.dart';

import '../../../data/repositories/wishlist_repository.dart';
import '../../../data/repositories/cart_repository.dart';

class ProductDetailController extends GetxController {
  final ProductRepository _productRepository = ProductRepository();

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  final Rxn<ProductModel> product = Rxn<ProductModel>();
  final RxList<ReviewModel> reviews = <ReviewModel>[].obs;

  final WishlistRepository _wishlistRepository = WishlistRepository();
  final RxBool isWishlistLoading = false.obs;
  final RxBool isFavorite = false.obs;

  final CartRepository _cartRepository = CartRepository();
  final RxBool isCartLoading = false.obs;

  String? slug;

  @override
  void onInit() {
    super.onInit();

    final args = Get.arguments;

    if (args is Map) {
      slug = args['slug']?.toString();

      if (args['product'] is ProductModel) {
        product.value = args['product'] as ProductModel;
      }
    }

    loadProduct();
  }

  Future<void> loadProduct() async {
    if (slug == null || slug!.isEmpty) {
      errorMessage.value = 'No se recibió el slug del producto.';
      return;
    }

    try {
      isLoading.value = true;
      errorMessage.value = '';

      final result = await _productRepository.getProductDetail(slug!);
      product.value = result;

      if (result.id != null) {
        await loadReviews(result.id!);
      }
    } catch (e) {
      errorMessage.value = e.toString().replaceAll('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadReviews(int productId) async {
    try {
      final result = await _productRepository.getProductReviews(productId);
      reviews.assignAll(result);
    } catch (_) {
      reviews.clear();
    }
  }

  Future<void> addToCart() async {
    final currentProduct = product.value;

    if (currentProduct == null || currentProduct.id == null) return;

    if (currentProduct.stock <= 0) {
      Get.snackbar(
        'Sin stock',
        'Este producto no tiene stock disponible.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final canContinue = AuthHelper.ensureLoggedIn(
      message: 'Debes iniciar sesión para agregar productos al carrito.',
      redirectRoute: AppRoutes.productDetail,
      redirectArguments: {
        'slug': currentProduct.slug,
        'product': currentProduct,
      },
    );

    if (!canContinue) return;

    try {
      isCartLoading.value = true;

      await _cartRepository.addToCart(
        productId: currentProduct.id!,
        quantity: 1,
      );

      Get.snackbar(
        'Carrito',
        'Producto agregado al carrito correctamente.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString().replaceAll('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isCartLoading.value = false;
    }
  }

  Future<void> toggleWishlist() async {
    final currentProduct = product.value;

    if (currentProduct == null || currentProduct.id == null) return;

    final canContinue = AuthHelper.ensureLoggedIn(
      message: 'Debes iniciar sesión para guardar favoritos.',
      redirectRoute: AppRoutes.productDetail,
      redirectArguments: {
        'slug': currentProduct.slug,
        'product': currentProduct,
      },
    );

    if (!canContinue) return;

    try {
      isWishlistLoading.value = true;

      final result = await _wishlistRepository.toggleWishlist(
        productId: currentProduct.id!,
      );

      isFavorite.value = result;

      Get.snackbar(
        'Wishlist',
        isFavorite.value
            ? 'Producto guardado en favoritos.'
            : 'Producto eliminado de favoritos.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString().replaceAll('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isWishlistLoading.value = false;
    }
  }
  
}
