import '../models/category_model.dart';
import '../providers/category_provider.dart';

class CategoryRepository {
  final CategoryProvider _categoryProvider = CategoryProvider();

  Future<List<CategoryModel>> getCategories() async {
    final response = await _categoryProvider.getCategories();

    final data = _extractList(response);

    return data
        .map((item) => CategoryModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  List<dynamic> _extractList(dynamic response) {
    if (response is Map && response['data'] is List) {
      return response['data'];
    }

    if (response is Map &&
        response['data'] is Map &&
        response['data']['data'] is List) {
      return response['data']['data'];
    }

    if (response is List) {
      return response;
    }

    return [];
  }
}
