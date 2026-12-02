import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/eligible_review_product_model.dart';
import '../../../data/models/review_model.dart';
import '../../../data/repositories/review_repository.dart';

class ReviewsController extends GetxController {
  final ReviewRepository _repository = ReviewRepository();

  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;
  final RxString errorMessage = ''.obs;

  final RxInt currentTab = 0.obs;

  final RxList<ReviewModel> myReviews = <ReviewModel>[].obs;
  final RxList<EligibleReviewProductModel> eligibleProducts =
      <EligibleReviewProductModel>[].obs;

  final RxInt rating = 5.obs;
  final commentController = TextEditingController();

  final Rxn<ReviewModel> editingReview = Rxn<ReviewModel>();
  final Rxn<EligibleReviewProductModel> selectedProduct =
      Rxn<EligibleReviewProductModel>();

  bool get isEditing => editingReview.value != null;

  @override
  void onReady() {
    super.onReady();
    loadData();
  }

  Future<void> loadData() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final results = await Future.wait([
        _repository.getMyReviews(),
        _repository.getEligibleProducts(),
      ]);

      myReviews.assignAll(results[0] as List<ReviewModel>);
      eligibleProducts.assignAll(
        results[1] as List<EligibleReviewProductModel>,
      );
    } catch (e) {
      errorMessage.value = e.toString().replaceAll('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  void changeTab(int index) {
    currentTab.value = index;
  }

  void openCreateForm(EligibleReviewProductModel item) {
    editingReview.value = null;
    selectedProduct.value = item;
    rating.value = 5;
    commentController.clear();
  }

  void openEditForm(ReviewModel review) {
    editingReview.value = review;
    selectedProduct.value = null;
    rating.value = review.rating <= 0 ? 5 : review.rating;
    commentController.text = review.comment ?? '';
  }

  void openEditFormFromEligible(EligibleReviewProductModel item) {
    final review = item.myReview;

    if (review == null) {
      Get.snackbar(
        'Reseña',
        'No se encontró la reseña para editar.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    editingReview.value = review;
    selectedProduct.value = item;
    rating.value = review.rating <= 0 ? 5 : review.rating;
    commentController.text = review.comment ?? '';
  }

  void setRating(int value) {
    rating.value = value;
  }

  Future<void> saveReview() async {
    final comment = commentController.text.trim();

    if (rating.value < 1 || rating.value > 5) {
      Get.snackbar(
        'Calificación requerida',
        'Selecciona una calificación entre 1 y 5.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      isSaving.value = true;

      if (isEditing) {
        final reviewId = editingReview.value?.id;

        if (reviewId == null) {
          Get.snackbar(
            'Error',
            'No se encontró la reseña para editar.',
            snackPosition: SnackPosition.BOTTOM,
          );
          return;
        }

        await _repository.updateReview(
          id: reviewId,
          rating: rating.value,
          comment: comment.isEmpty ? null : comment,
        );

        isSaving.value = false;

        await closeReviewForm();

        Get.snackbar(
          'Reseña',
          'Reseña actualizada correctamente.',
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        final productId = selectedProduct.value?.product.id;

        if (productId == null) {
          Get.snackbar(
            'Producto',
            'No se encontró el producto para reseñar.',
            snackPosition: SnackPosition.BOTTOM,
          );
          return;
        }

        await _repository.createReview(
          productId: productId,
          rating: rating.value,
          comment: comment.isEmpty ? null : comment,
        );

        isSaving.value = false;

        await closeReviewForm();

        Get.snackbar(
          'Reseña',
          'Reseña creada correctamente.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }

      await loadData();
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString().replaceAll('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> deleteReview(ReviewModel review) async {
    if (review.id == null) return;

    try {
      await _repository.deleteReview(review.id!);

      myReviews.removeWhere((item) => item.id == review.id);

      Get.snackbar(
        'Reseña',
        'Reseña eliminada correctamente.',
        snackPosition: SnackPosition.BOTTOM,
      );

      await loadData();
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString().replaceAll('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> closeReviewForm() async {
    FocusManager.instance.primaryFocus?.unfocus();

    await Future.delayed(const Duration(milliseconds: 100));

    if (Get.isBottomSheetOpen == true) {
      Get.back();
    }
  }

  @override
  void onClose() {
    commentController.dispose();
    super.onClose();
  }
}
