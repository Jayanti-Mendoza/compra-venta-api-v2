import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/brand_model.dart';
import '../../../data/models/category_model.dart';
import '../../../data/models/product_model.dart';
import '../controllers/products_controller.dart';

class ProductsView extends GetView<ProductsController> {
  const ProductsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        appBar: AppBar(
          title: Text(controller.title.value),
          actions: [
            IconButton(
              onPressed: _showFiltersBottomSheet,
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.tune_rounded),
                  if (controller.activeFiltersCount > 0)
                    Positioned(
                      right: -6,
                      top: -6,
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          controller.activeFiltersCount.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            _searchBox(),
            _activeFiltersBox(),
            Expanded(
              child: _productsContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _searchBox() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: TextField(
        controller: controller.searchController,
        textInputAction: TextInputAction.search,
        onSubmitted: (_) => controller.searchProducts(),
        decoration: InputDecoration(
          hintText: 'Buscar productos...',
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (controller.searchController.text.isNotEmpty)
                IconButton(
                  onPressed: () {
                    controller.searchController.clear();
                    controller.loadProducts();
                  },
                  icon: const Icon(Icons.close_rounded),
                ),
              IconButton(
                onPressed: controller.searchProducts,
                icon: const Icon(Icons.send_rounded),
              ),
            ],
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  Widget _activeFiltersBox() {
    if (controller.activeFiltersCount == 0) {
      return const SizedBox.shrink();
    }

    final filters = <Widget>[];

    if (controller.selectedCategoryName.value.isNotEmpty) {
      filters.add(_chip('Categoría: ${controller.selectedCategoryName.value}'));
    }

    if (controller.selectedBrandName.value.isNotEmpty) {
      filters.add(_chip('Marca: ${controller.selectedBrandName.value}'));
    }

    if (controller.minPriceController.text.trim().isNotEmpty) {
      filters.add(_chip('Min: S/ ${controller.minPriceController.text.trim()}'));
    }

    if (controller.maxPriceController.text.trim().isNotEmpty) {
      filters.add(_chip('Max: S/ ${controller.maxPriceController.text.trim()}'));
    }

    if (controller.sort.value.isNotEmpty) {
      filters.add(_chip(_sortLabel(controller.sort.value)));
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          ...filters,
          ActionChip(
            label: const Text('Limpiar'),
            avatar: const Icon(Icons.cleaning_services_rounded, size: 18),
            onPressed: controller.clearFilters,
          ),
        ],
      ),
    );
  }

  Widget _chip(String text) {
    return Chip(
      label: Text(text),
      backgroundColor: const Color(0xFFEFF6FF),
      labelStyle: const TextStyle(
        color: Color(0xFF1D4ED8),
        fontWeight: FontWeight.w600,
      ),
    );
  }

  String _sortLabel(String value) {
    if (value == 'price_asc') return 'Precio menor a mayor';
    if (value == 'price_desc') return 'Precio mayor a menor';
    return 'Orden aplicado';
  }

  Widget _productsContent() {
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
                onPressed: () => controller.loadProducts(refresh: true),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    if (controller.products.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => controller.loadProducts(refresh: true),
        child: ListView(
          children: const [
            SizedBox(height: 120),
            Icon(
              Icons.inventory_2_outlined,
              size: 70,
              color: Colors.grey,
            ),
            SizedBox(height: 12),
            Center(
              child: Text('No encontramos productos con esos filtros.'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => controller.loadProducts(refresh: true),
      child: GridView.builder(
        padding: const EdgeInsets.all(16),
        controller: controller.scrollController,
        itemCount:
            controller.products.length +
            (controller.isLoadingMore.value ? 2 : 0),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: 0.64,
        ),
        itemBuilder: (context, index) {
          if (index >= controller.products.length) {
            return const Center(child: CircularProgressIndicator());
          }
          final product = controller.products[index];

          return _productCard(product);
        },
      ),
    );
  }

  Widget _productCard(ProductModel product) {
    return InkWell(
      onTap: () => controller.goToDetail(product),
      borderRadius: BorderRadius.circular(18),
      child: Container(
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
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name ?? 'Producto',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      product.brand?.name ?? 'Sin marca',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'S/ ${product.price.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Color(0xFF2563EB),
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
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
          size: 45,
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
              size: 45,
              color: Color(0xFF2563EB),
            ),
          );
        },
      ),
    );
  }

  void _showFiltersBottomSheet() {
    Get.bottomSheet(
      Obx(
        () => Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(26),
            ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Filtros',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Get.back(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  _categoryDropdown(),

                  const SizedBox(height: 16),

                  _brandDropdown(),

                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: controller.minPriceController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Precio mínimo',
                            prefixText: 'S/ ',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: controller.maxPriceController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Precio máximo',
                            prefixText: 'S/ ',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  DropdownButtonFormField<String>(
                    value: controller.sort.value.isEmpty ? '' : controller.sort.value,
                    decoration: InputDecoration(
                      labelText: 'Ordenar por',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: '',
                        child: Text('Por defecto'),
                      ),
                      DropdownMenuItem(
                        value: 'price_asc',
                        child: Text('Precio menor a mayor'),
                      ),
                      DropdownMenuItem(
                        value: 'price_desc',
                        child: Text('Precio mayor a menor'),
                      ),
                    ],
                    onChanged: (value) {
                      controller.changeSort(value ?? '');
                    },
                  ),

                  const SizedBox(height: 24),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Get.back();
                            controller.clearFilters();
                          },
                          icon: const Icon(Icons.cleaning_services_rounded),
                          label: const Text('Limpiar'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: controller.applyFilters,
                          icon: const Icon(Icons.check_rounded),
                          label: const Text('Aplicar'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _categoryDropdown() {
    return DropdownButtonFormField<int?>(
      value: controller.categoryId.value,
      decoration: InputDecoration(
        labelText: 'Categoría',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      items: [
        const DropdownMenuItem<int?>(
          value: null,
          child: Text('Todas las categorías'),
        ),
        ...controller.categories.map(
          (CategoryModel category) => DropdownMenuItem<int?>(
            value: category.id,
            child: Text(category.name ?? 'Sin nombre'),
          ),
        ),
      ],
      onChanged: (value) {
        final category = controller.categories.firstWhereOrNull(
          (item) => item.id == value,
        );

        controller.selectCategory(category);
      },
    );
  }

  Widget _brandDropdown() {
    return DropdownButtonFormField<int?>(
      value: controller.brandId.value,
      decoration: InputDecoration(
        labelText: 'Marca',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      items: [
        const DropdownMenuItem<int?>(
          value: null,
          child: Text('Todas las marcas'),
        ),
        ...controller.brands.map(
          (BrandModel brand) => DropdownMenuItem<int?>(
            value: brand.id,
            child: Text(brand.name ?? 'Sin nombre'),
          ),
        ),
      ],
      onChanged: (value) {
        final brand = controller.brands.firstWhereOrNull(
          (item) => item.id == value,
        );

        controller.selectBrand(brand);
      },
    );
  }
}