import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/product_model.dart';
import '../../../routes/app_routes.dart';
import '../../../services/auth_service.dart';
import '../controllers/home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final pages = [
      _homeContent(),
      _placeholderPage('Buscar / Productos'),
      _placeholderPage('Wishlist'),
      _placeholderPage('Carrito'),
      _placeholderPage('Perfil'),
    ];

    return Obx(
      () => Scaffold(
        appBar: AppBar(
          title: const Text('Ecommerce App'),
          actions: [
            IconButton(
              onPressed: controller.loadHomeData,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        body: pages[controller.currentIndex.value],
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: controller.currentIndex.value,
          onTap: controller.changeTab,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: const Color(0xFF2563EB),
          unselectedItemColor: Colors.grey,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded),
              label: 'Inicio',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.search_rounded),
              label: 'Buscar',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.favorite_border_rounded),
              label: 'Wishlist',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.shopping_cart_outlined),
              label: 'Carrito',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              label: 'Perfil',
            ),
          ],
        ),
      ),
    );
  }

  Widget _homeContent() {
    final authService = Get.find<AuthService>();

    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(
          child: CircularProgressIndicator(),
        );
      }

      if (controller.errorMessage.value.isNotEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  size: 60,
                  color: Colors.redAccent,
                ),
                const SizedBox(height: 12),
                Text(
                  controller.errorMessage.value,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: controller.loadHomeData,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: controller.loadHomeData,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _header(authService),
            const SizedBox(height: 24),
            _sectionTitle('Categorías'),
            const SizedBox(height: 12),
            _categoriesList(),
            const SizedBox(height: 24),
            _sectionTitle('Marcas'),
            const SizedBox(height: 12),
            _brandsList(),
            const SizedBox(height: 24),
            _sectionTitle('Productos destacados'),
            const SizedBox(height: 12),
            _featuredProductsList(),
          ],
        ),
      );
    });
  }

  Widget _header(AuthService authService) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF2563EB),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Obx(
        () => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              authService.isLoggedIn.value
                  ? 'Hola, ${authService.currentUser.value?.name ?? 'Cliente'}'
                  : 'Bienvenido',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              authService.isLoggedIn.value
                  ? 'Explora productos y continúa comprando.'
                  : 'Explora el catálogo sin iniciar sesión.',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 16),
            if (!authService.isLoggedIn.value)
              ElevatedButton.icon(
                onPressed: () => Get.toNamed(
                  AppRoutes.login,
                  arguments: {'redirect_route': AppRoutes.home},
                ),
                icon: const Icon(Icons.login_rounded),
                label: const Text('Iniciar sesión'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF2563EB),
                ),
              ),
            if (authService.isLoggedIn.value)
              ElevatedButton.icon(
                onPressed: () async {
                  await authService.logout();
                  Get.offAllNamed(AppRoutes.home);
                },
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Cerrar sesión'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF2563EB),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _categoriesList() {
    if (controller.categories.isEmpty) {
      return const Text('No hay categorías disponibles.');
    }

    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: controller.categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final category = controller.categories[index];

          return InkWell(
            onTap: () {
              Get.toNamed(
                AppRoutes.products,
                arguments: {
                  'title': 'Categoría: ${category.name ?? ''}',
                  'category_id': category.id,
                },
              );
            },
            borderRadius: BorderRadius.circular(30),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: const Color(0xFFBFDBFE),
                ),
              ),
              child: Text(
                category.name ?? 'Categoría',
                style: const TextStyle(
                  color: Color(0xFF1D4ED8),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _brandsList() {
    if (controller.brands.isEmpty) {
      return const Text('No hay marcas disponibles.');
    }

    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: controller.brands.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final brand = controller.brands[index];

          return InkWell(
            onTap: () {
              Get.toNamed(
                AppRoutes.products,
                arguments: {
                  'title': 'Marca: ${brand.name ?? ''}',
                  'brand_id': brand.id,
                },
              );
            },
            borderRadius: BorderRadius.circular(30),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: const Color(0xFFE2E8F0),
                ),
              ),
              child: Text(
                brand.name ?? 'Marca',
                style: const TextStyle(
                  color: Color(0xFF334155),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _featuredProductsList() {
    if (controller.featuredProducts.isEmpty) {
      return const Text('No hay productos destacados disponibles.');
    }

    return SizedBox(
      height: 265,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: controller.featuredProducts.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          final product = controller.featuredProducts[index];

          return _productCard(product);
        },
      ),
    );
  }

  Widget _productCard(ProductModel product) {
    return InkWell(
      onTap: () {
        Get.toNamed(
          AppRoutes.productDetail,
          arguments: {'slug': product.slug, 'product': product},
        );
      },
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: 180,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _productImage(product),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name ?? 'Producto',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    product.brand?.name ?? 'Marca no definida',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'S/ ${product.price.toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: Color(0xFF2563EB),
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product.stock > 0 ? 'Stock: ${product.stock}' : 'Sin stock',
                    style: TextStyle(
                      color: product.stock > 0 ? Colors.green : Colors.red,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _productImage(ProductModel product) {
    if (product.image == null || product.image!.isEmpty) {
      return Container(
        height: 120,
        width: double.infinity,
        decoration: const BoxDecoration(
          color: Color(0xFFEFF6FF),
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(18),
          ),
        ),
        child: const Icon(
          Icons.image_outlined,
          size: 50,
          color: Color(0xFF2563EB),
        ),
      );
    }

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(18),
      ),
      child: Image.network(
        product.image!,
        height: 120,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) {
          return Container(
            height: 120,
            width: double.infinity,
            color: const Color(0xFFEFF6FF),
            child: const Icon(
              Icons.broken_image_outlined,
              size: 50,
              color: Color(0xFF2563EB),
            ),
          );
        },
      ),
    );
  }

  Widget _placeholderPage(String title) {
    return Center(
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}