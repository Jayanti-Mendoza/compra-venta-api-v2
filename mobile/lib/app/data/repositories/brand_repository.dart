import '../models/brand_model.dart';
import '../providers/brand_provider.dart';

class BrandRepository {
  final BrandProvider _brandProvider = BrandProvider();

  Future<List<BrandModel>> getBrands() async {
    final response = await _brandProvider.getBrands();

    final data = _extractList(response);

    return data
        .map((item) => BrandModel.fromJson(Map<String, dynamic>.from(item)))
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
