import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/brand_model.dart';
import '../../../data/models/category_model.dart';
import '../../../data/models/product_model.dart';
import '../../../data/repositories/brand_repository.dart';
import '../../../data/repositories/category_repository.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../routes/app_routes.dart';

class ProductsController extends GetxController {
  final ProductRepository _productRepository = ProductRepository();
  final CategoryRepository _categoryRepository = CategoryRepository();
  final BrandRepository _brandRepository = BrandRepository();

  final searchController = TextEditingController();
  final minPriceController = TextEditingController();
  final maxPriceController = TextEditingController();

  final RxBool isLoading = false.obs;
  final RxBool isLoadingFilters = false.obs;
  final RxString errorMessage = ''.obs;

  final RxList<ProductModel> products = <ProductModel>[].obs;
  final RxList<CategoryModel> categories = <CategoryModel>[].obs;
  final RxList<BrandModel> brands = <BrandModel>[].obs;

  final RxString title = 'Productos'.obs;

  final RxnInt categoryId = RxnInt();
  final RxnInt brandId = RxnInt();

  final RxString selectedCategoryName = ''.obs;
  final RxString selectedBrandName = ''.obs;
  final RxString sort = ''.obs;

  final scrollController = ScrollController();

  final RxBool isLoadingMore = false.obs;
  final RxBool hasMore = true.obs;

  int currentPage = 1;
  int lastPage = 1;
  final int perPage = 20;

  @override
  void onInit() {
    super.onInit();

    _resetState();

    final args = Get.arguments;

    if (args is Map) {
      if (args['title'] != null) {
        title.value = args['title'].toString();
      }

      if (args['category_id'] != null) {
        categoryId.value = int.tryParse(args['category_id'].toString());
      }

      if (args['brand_id'] != null) {
        brandId.value = int.tryParse(args['brand_id'].toString());
      }

      if (args['search'] != null) {
        searchController.text = args['search'].toString();
      }
    }

    scrollController.addListener(_onScroll);
  }

  @override
  void onReady() {
    super.onReady();
    loadInitialData();
  }

  void _onScroll() {
    if (!scrollController.hasClients) return;

    final position = scrollController.position;

    if (position.pixels >= position.maxScrollExtent - 300) {
      loadProducts(refresh: false);
    }
  }

  void _resetState() {
    products.clear();
    categories.clear();
    brands.clear();

    errorMessage.value = '';
    isLoading.value = false;
    isLoadingMore.value = false;
    isLoadingFilters.value = false;

    currentPage = 1;
    lastPage = 1;
    hasMore.value = true;

    categoryId.value = null;
    brandId.value = null;

    selectedCategoryName.value = '';
    selectedBrandName.value = '';
    sort.value = '';

    searchController.clear();
    minPriceController.clear();
    maxPriceController.clear();

    title.value = 'Productos';
  }

  Future<void> loadInitialData() async {
    await loadFilters();
    await loadProducts(refresh: true);
  }

  Future<void> loadFilters() async {
    try {
      isLoadingFilters.value = true;

      final results = await Future.wait([
        _categoryRepository.getCategories(),
        _brandRepository.getBrands(),
      ]);

      categories.assignAll(results[0] as List<CategoryModel>);
      brands.assignAll(results[1] as List<BrandModel>);

      if (categoryId.value != null) {
        final category = categories.firstWhereOrNull(
          (item) => item.id == categoryId.value,
        );

        selectedCategoryName.value = category?.name ?? '';
      }

      if (brandId.value != null) {
        final brand = brands.firstWhereOrNull(
          (item) => item.id == brandId.value,
        );

        selectedBrandName.value = brand?.name ?? '';
      }
    } catch (_) {
      categories.clear();
      brands.clear();
    } finally {
      isLoadingFilters.value = false;
    }
  }

  Future<void> loadProducts({bool refresh = true}) async {
    if (!refresh &&
        (isLoading.value || isLoadingMore.value || !hasMore.value)) {
      return;
    }

    try {
      if (refresh) {
        isLoading.value = true;
        errorMessage.value = '';

        currentPage = 1;
        lastPage = 1;
        hasMore.value = true;

        products.clear();
      } else {
        isLoadingMore.value = true;
      }

      final minPrice = double.tryParse(minPriceController.text.trim());
      final maxPrice = double.tryParse(maxPriceController.text.trim());

      final result = await _productRepository.getProductsPaginated(
        search: searchController.text.trim(),
        categoryId: categoryId.value,
        brandId: brandId.value,
        minPrice: minPrice,
        maxPrice: maxPrice,
        sort: sort.value,
        page: currentPage,
        perPage: perPage,
      );

      if (refresh) {
        products.assignAll(result.products);
      } else {
        products.addAll(result.products);
      }

      currentPage = result.currentPage + 1;
      lastPage = result.lastPage;
      hasMore.value = result.hasMore;
    } catch (e) {
      if (refresh) {
        errorMessage.value = e.toString().replaceAll('Exception: ', '');
      }
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  void searchProducts() {
    loadProducts(refresh: true);
  }

  void selectCategory(CategoryModel? category) {
    categoryId.value = category?.id;
    selectedCategoryName.value = category?.name ?? '';
  }

  void selectBrand(BrandModel? brand) {
    brandId.value = brand?.id;
    selectedBrandName.value = brand?.name ?? '';
  }

  void changeSort(String value) {
    sort.value = value;
  }

  void applyFilters() {
    Get.back();
    loadProducts(refresh: true);
  }

  void clearFilters() {
    searchController.clear();
    minPriceController.clear();
    maxPriceController.clear();

    categoryId.value = null;
    brandId.value = null;

    selectedCategoryName.value = '';
    selectedBrandName.value = '';
    sort.value = '';

    title.value = 'Productos';

    loadProducts(refresh: true);
  }

  int get activeFiltersCount {
    int count = 0;

    if (searchController.text.trim().isNotEmpty) count++;
    if (categoryId.value != null) count++;
    if (brandId.value != null) count++;
    if (minPriceController.text.trim().isNotEmpty) count++;
    if (maxPriceController.text.trim().isNotEmpty) count++;
    if (sort.value.isNotEmpty) count++;

    return count;
  }

  void goToDetail(ProductModel product) {
    if (product.slug == null || product.slug!.isEmpty) {
      Get.snackbar(
        'Producto',
        'Este producto no tiene slug.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    Get.toNamed(
      AppRoutes.productDetail,
      arguments: {'slug': product.slug, 'product': product},
    );
  }

  @override
  void onClose() {
    scrollController.dispose();
    searchController.dispose();
    minPriceController.dispose();
    maxPriceController.dispose();
    super.onClose();
  }
}
