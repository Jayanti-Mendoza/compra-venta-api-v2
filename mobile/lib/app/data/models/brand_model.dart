class BrandModel {
  final int? id;
  final String? name;
  final String? slug;
  final String? description;

  BrandModel({
    this.id,
    this.name,
    this.slug,
    this.description,
  });

  factory BrandModel.fromJson(Map<String, dynamic> json) {
    return BrandModel(
      id: json['id'],
      name: json['name']?.toString(),
      slug: json['slug']?.toString(),
      description: json['description']?.toString(),
    );
  }
}