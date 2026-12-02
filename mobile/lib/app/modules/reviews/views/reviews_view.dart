import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/eligible_review_product_model.dart';
import '../../../data/models/product_model.dart';
import '../../../data/models/review_model.dart';
import '../controllers/reviews_controller.dart';

class ReviewsView extends GetView<ReviewsController> {
  const ReviewsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        appBar: AppBar(
          title: const Text('Mis reseñas'),
          actions: [
            IconButton(
              onPressed: controller.loadData,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        body: Column(
          children: [
            _tabs(),
            Expanded(
              child: _content(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabs() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: ChoiceChip(
              selected: controller.currentTab.value == 0,
              label: const Center(
                child: Text('Mis reseñas'),
              ),
              onSelected: (_) => controller.changeTab(0),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ChoiceChip(
              selected: controller.currentTab.value == 1,
              label: const Center(
                child: Text('Comprados'),
              ),
              onSelected: (_) => controller.changeTab(1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _content() {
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
                onPressed: controller.loadData,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    if (controller.currentTab.value == 0) {
      return _myReviewsList();
    }

    return _eligibleProductsList();
  }

  Widget _myReviewsList() {
    if (controller.myReviews.isEmpty) {
      return RefreshIndicator(
        onRefresh: controller.loadData,
        child: ListView(
          children: const [
            SizedBox(height: 130),
            Icon(
              Icons.rate_review_outlined,
              size: 80,
              color: Colors.grey,
            ),
            SizedBox(height: 12),
            Center(
              child: Text(
                'Aún no tienes reseñas registradas.',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: controller.loadData,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: controller.myReviews.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final review = controller.myReviews[index];

          return _reviewCard(review);
        },
      ),
    );
  }

  Widget _eligibleProductsList() {
    if (controller.eligibleProducts.isEmpty) {
      return RefreshIndicator(
        onRefresh: controller.loadData,
        child: ListView(
          children: const [
            SizedBox(height: 130),
            Icon(
              Icons.shopping_bag_outlined,
              size: 80,
              color: Colors.grey,
            ),
            SizedBox(height: 12),
            Center(
              child: Text(
                'No tienes productos pagados disponibles para reseñar.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: controller.loadData,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: controller.eligibleProducts.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = controller.eligibleProducts[index];

          return _eligibleProductCard(item);
        },
      ),
    );
  }

  Widget _reviewCard(ReviewModel review) {
    final product = review.product;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _productImage(product),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product?.name ?? 'Producto',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                _stars(review.rating),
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
                const SizedBox(height: 10),
                Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: () {
                        controller.openEditForm(review);
                        _showReviewForm();
                      },
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text('Editar'),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () => _confirmDelete(review),
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: Colors.redAccent,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _eligibleProductCard(EligibleReviewProductModel item) {
    final product = item.product;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          _productImage(product),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name ?? 'Producto',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  product.brand?.name ?? 'Sin marca',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  item.hasMyReview
                      ? 'Ya reseñaste este producto'
                      : 'Disponible para reseñar',
                  style: TextStyle(
                    color: item.hasMyReview ? Colors.green : Colors.orange,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: () {
                    if (item.hasMyReview) {
                      controller.openEditFormFromEligible(item);
                    } else {
                      controller.openCreateForm(item);
                    }

                    _showReviewForm();
                  },
                  icon: Icon(
                    item.hasMyReview
                        ? Icons.edit_outlined
                        : Icons.rate_review_outlined,
                  ),
                  label: Text(
                    item.hasMyReview ? 'Editar reseña' : 'Reseñar',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _productImage(ProductModel? product) {
    final image = product?.image;

    if (image == null || image.isEmpty) {
      return Container(
        width: 82,
        height: 82,
        decoration: BoxDecoration(
          color: const Color(0xFFEFF6FF),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(
          Icons.image_outlined,
          color: Color(0xFF2563EB),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.network(
        image,
        width: 82,
        height: 82,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) {
          return Container(
            width: 82,
            height: 82,
            color: const Color(0xFFEFF6FF),
            child: const Icon(
              Icons.broken_image_outlined,
              color: Color(0xFF2563EB),
            ),
          );
        },
      ),
    );
  }

  Widget _stars(int rating) {
    return Row(
      children: List.generate(
        5,
        (index) => Icon(
          index < rating ? Icons.star_rounded : Icons.star_border_rounded,
          color: Colors.amber,
          size: 20,
        ),
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(
        color: const Color(0xFFE2E8F0),
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  void _showReviewForm() {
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
                  Text(
                    controller.isEditing ? 'Editar reseña' : 'Nueva reseña',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 18),

                  const Text(
                    'Calificación',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Row(
                    children: List.generate(
                      5,
                      (index) {
                        final value = index + 1;

                        return IconButton(
                          onPressed: () => controller.setRating(value),
                          icon: Icon(
                            value <= controller.rating.value
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            color: Colors.amber,
                            size: 34,
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 14),

                  TextField(
                    controller: controller.commentController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      labelText: 'Comentario opcional',
                      hintText: 'Cuéntanos tu experiencia con el producto...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: controller.isSaving.value
                              ? null
                              : () async {
                                  await controller.closeReviewForm();
                                },
                          child: const Text('Cancelar'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: controller.isSaving.value
                              ? null
                              : controller.saveReview,
                          child: Text(
                            controller.isSaving.value
                                ? 'Guardando...'
                                : 'Guardar',
                          ),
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

  void _confirmDelete(ReviewModel review) {
    Get.dialog(
      AlertDialog(
        title: const Text('Eliminar reseña'),
        content: const Text(
          '¿Estás seguro de eliminar esta reseña?',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.deleteReview(review);
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}