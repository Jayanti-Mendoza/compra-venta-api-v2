import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/product_model.dart';
import '../../../data/models/review_model.dart';
import '../controllers/product_detail_controller.dart';

class ProductDetailView extends GetView<ProductDetailController> {
  const ProductDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        appBar: AppBar(
          title: Text(controller.product.value?.name ?? 'Detalle'),
        ),
        body: _content(),
        bottomNavigationBar: controller.product.value == null
            ? null
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Obx(
                          () => OutlinedButton.icon(
                            onPressed: controller.isWishlistLoading.value
                                ? null
                                : controller.toggleWishlist,
                            icon: Icon(
                              controller.isFavorite.value
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              color: controller.isFavorite.value
                                  ? Colors.redAccent
                                  : null,
                            ),
                            label: Text(
                              controller.isWishlistLoading.value
                                  ? 'Guardando...'
                                  : controller.isFavorite.value
                                  ? 'Guardado'
                                  : 'Favorito',
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Obx(
                          () => ElevatedButton.icon(
                            onPressed: controller.isCartLoading.value
                                ? null
                                : controller.addToCart,
                            icon: const Icon(Icons.shopping_cart_outlined),
                            label: Text(
                              controller.isCartLoading.value
                                  ? 'Agregando...'
                                  : 'Carrito',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _content() {
    if (controller.isLoading.value && controller.product.value == null) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (controller.errorMessage.value.isNotEmpty &&
        controller.product.value == null) {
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
                onPressed: controller.loadProduct,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    final product = controller.product.value;

    if (product == null) {
      return const Center(
        child: Text('Producto no encontrado.'),
      );
    }

    return RefreshIndicator(
      onRefresh: controller.loadProduct,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _productImage(product),
          const SizedBox(height: 20),
          Text(
            product.name ?? 'Producto',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            product.brand?.name ?? 'Marca no definida',
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 16),
          _priceBox(product),
          const SizedBox(height: 20),
          _infoBox(product),
          const SizedBox(height: 20),
          _description(product),
          const SizedBox(height: 24),
          _reviewsSection(),
          const SizedBox(height: 90),
        ],
      ),
    );
  }

  Widget _productImage(ProductModel product) {
    if (product.image == null || product.image!.isEmpty) {
      return Container(
        height: 260,
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFFEFF6FF),
          borderRadius: BorderRadius.circular(22),
        ),
        child: const Icon(
          Icons.image_outlined,
          size: 80,
          color: Color(0xFF2563EB),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Image.network(
        product.image!,
        height: 260,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) {
          return Container(
            height: 260,
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Icon(
              Icons.broken_image_outlined,
              size: 80,
              color: Color(0xFF2563EB),
            ),
          );
        },
      ),
    );
  }

  Widget _priceBox(ProductModel product) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'S/ ${product.price.toStringAsFixed(2)}',
              style: const TextStyle(
                color: Color(0xFF2563EB),
                fontWeight: FontWeight.bold,
                fontSize: 26,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: product.stock > 0 ? Colors.green : Colors.red,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(
              product.stock > 0 ? 'Stock: ${product.stock}' : 'Sin stock',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoBox(ProductModel product) {
    return Row(
      children: [
        Expanded(
          child: _infoItem(
            icon: Icons.category_outlined,
            label: 'Categoría',
            value: product.category?.name ?? 'Sin categoría',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _infoItem(
            icon: Icons.sell_outlined,
            label: 'Marca',
            value: product.brand?.name ?? 'Sin marca',
          ),
        ),
      ],
    );
  }

  Widget _infoItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: const Color(0xFF2563EB),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _description(ProductModel product) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Descripción',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          product.description?.isNotEmpty == true
              ? product.description!
              : 'Este producto no tiene descripción disponible.',
          style: const TextStyle(
            height: 1.5,
            color: Color(0xFF475569),
          ),
        ),
      ],
    );
  }

  Widget _reviewsSection() {
    return Obx(() {
      if (controller.reviews.isEmpty) {
        return const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Reseñas',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text('Este producto todavía no tiene reseñas.'),
          ],
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Reseñas',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...controller.reviews.map(_reviewItem),
        ],
      );
    });
  }

  Widget _reviewItem(ReviewModel review) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.person_outline_rounded,
                size: 20,
                color: Color(0xFF2563EB),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  review.userName ?? 'Cliente',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Row(
                children: List.generate(
                  5,
                  (index) => Icon(
                    index < review.rating
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    color: Colors.amber,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
          if (review.comment != null && review.comment!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              review.comment!,
              style: const TextStyle(
                color: Color(0xFF475569),
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}