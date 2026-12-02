import 'package:get/get.dart';

import '../../../data/models/brand_model.dart';
import '../../../data/models/category_model.dart';
import '../../../data/models/product_model.dart';
import '../../../data/repositories/brand_repository.dart';
import '../../../data/repositories/category_repository.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../routes/app_routes.dart';
import '../../../utils/auth_helper.dart';

class HomeController extends GetxController {
  final CategoryRepository _categoryRepository = CategoryRepository();
  final BrandRepository _brandRepository = BrandRepository();
  final ProductRepository _productRepository = ProductRepository();

  final RxInt currentIndex = 0.obs;

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  final RxList<CategoryModel> categories = <CategoryModel>[].obs;
  final RxList<BrandModel> brands = <BrandModel>[].obs;
  final RxList<ProductModel> featuredProducts = <ProductModel>[].obs;

  @override
  void onInit() {
    super.onInit();

    final args = Get.arguments;

    if (args is Map && args['tab'] != null) {
      currentIndex.value = args['tab'];
    }

    loadHomeData();
  }

  Future<void> loadHomeData() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final results = await Future.wait([
        _categoryRepository.getCategories(),
        _brandRepository.getBrands(),
        _productRepository.getFeaturedProducts(limit: 10),
      ]);

      categories.assignAll(results[0] as List<CategoryModel>);
      brands.assignAll(results[1] as List<BrandModel>);
      featuredProducts.assignAll(results[2] as List<ProductModel>);
    } catch (e) {
      errorMessage.value = e.toString().replaceAll('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  void changeTab(int index) {
    if (index == 1) {
      if (Get.currentRoute == AppRoutes.products) return;

      Get.toNamed(
        AppRoutes.products,
        arguments: {'title': 'Productos', 'reset': true},
        preventDuplicates: false,
      );

      return;
    }

    if (index == 2) {
      final canContinue = AuthHelper.ensureLoggedIn(
        message: 'Debes iniciar sesión para ver tus favoritos.',
        redirectRoute: AppRoutes.wishlist,
      );

      if (!canContinue) return;

      Get.toNamed(AppRoutes.wishlist, preventDuplicates: false);

      return;
    }

    if (index == 3) {
      final canContinue = AuthHelper.ensureLoggedIn(
        message: 'Debes iniciar sesión para ver tu carrito.',
        redirectRoute: AppRoutes.cart,
      );

      if (!canContinue) return;

      Get.toNamed(AppRoutes.cart, preventDuplicates: false);

      return;
    }

    if (index == 4) {
      final canContinue = AuthHelper.ensureLoggedIn(
        message: 'Debes iniciar sesión para ver tu perfil.',
        redirectRoute: AppRoutes.profile,
      );

      if (!canContinue) return;

      Get.toNamed(AppRoutes.profile, preventDuplicates: false);

      return;
    }

    currentIndex.value = index;
  }

}
