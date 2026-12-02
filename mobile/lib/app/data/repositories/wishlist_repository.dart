import '../models/wishlist_model.dart';
import '../providers/wishlist_provider.dart';

class WishlistRepository {
  final WishlistProvider _wishlistProvider = WishlistProvider();

  Future<List<WishlistModel>> getWishlist() async {
    final response = await _wishlistProvider.getWishlist();

    final data = _extractWishlistList(response);

    return data
        .map(
          (item) => WishlistModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }

  Future<bool> toggleWishlist({
    required int productId,
  }) async {
    final response = await _wishlistProvider.toggleWishlist(
      productId: productId,
    );

    return _extractIsFavorite(response);
  }

  Future<void> removeFromWishlist({
    required int productId,
  }) async {
    await _wishlistProvider.removeFromWishlist(
      productId: productId,
    );
  }

  List<dynamic> _extractWishlistList(dynamic response) {
    /*
      Tu backend devuelve:
      {
        "success": true,
        "data": {
          "items": [...],
          "total_items": 5
        }
      }
    */
    if (response is Map &&
        response['data'] is Map &&
        response['data']['items'] is List) {
      return response['data']['items'];
    }

    /*
      Por compatibilidad si luego cambias a:
      {
        "data": {
          "wishlist": [...]
        }
      }
    */
    if (response is Map &&
        response['data'] is Map &&
        response['data']['wishlist'] is List) {
      return response['data']['wishlist'];
    }

    /*
      Caso paginado opcional:
      {
        "data": {
          "wishlist": {
            "data": [...]
          }
        }
      }
    */
    if (response is Map &&
        response['data'] is Map &&
        response['data']['wishlist'] is Map &&
        response['data']['wishlist']['data'] is List) {
      return response['data']['wishlist']['data'];
    }

    if (response is Map && response['data'] is List) {
      return response['data'];
    }

    if (response is List) {
      return response;
    }

    return [];
  }

  bool _extractIsFavorite(dynamic response) {
    /*
      Tu backend devuelve:
      {
        "data": {
          "is_favorite": true / false
        }
      }
    */
    if (response is Map &&
        response['data'] is Map &&
        response['data']['is_favorite'] != null) {
      return response['data']['is_favorite'] == true;
    }

    return false;
  }
}