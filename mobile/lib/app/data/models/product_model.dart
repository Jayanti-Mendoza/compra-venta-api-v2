import 'brand_model.dart';
import 'category_model.dart';

class ProductModel {
  final int? id;
  final int? categoryId;
  final int? brandId;
  final String? name;
  final String? slug;
  final String? description;
  final double price;
  final double? price2;
  final int stock;
  final String? image;
  final String? status;
  final CategoryModel? category;
  final BrandModel? brand;

  ProductModel({
    this.id,
    this.categoryId,
    this.brandId,
    this.name,
    this.slug,
    this.description,
    required this.price,
    this.price2,
    required this.stock,
    this.image,
    this.status,
    this.category,
    this.brand,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'],
      categoryId: json['category_id'],
      brandId: json['brand_id'],
      name: json['name']?.toString(),
      slug: json['slug']?.toString(),
      description: json['description']?.toString(),
      price: double.tryParse(json['price']?.toString() ?? '0') ?? 0,
      price2: json['price2'] == null
          ? null
          : double.tryParse(json['price2'].toString()),
      stock: int.tryParse(json['stock']?.toString() ?? '0') ?? 0,
      image: json['image']?.toString(),
      status: json['status']?.toString(),
      category: json['category'] != null
          ? CategoryModel.fromJson(Map<String, dynamic>.from(json['category']))
          : null,
      brand: json['brand'] != null
          ? BrandModel.fromJson(Map<String, dynamic>.from(json['brand']))
          : null,
    );
  }
}
