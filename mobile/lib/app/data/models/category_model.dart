class CategoryModel {
  final int? id;
  final String? name;
  final String? slug;
  final String? description;

  CategoryModel({
    this.id,
    this.name,
    this.slug,
    this.description,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'],
      name: json['name']?.toString(),
      slug: json['slug']?.toString(),
      description: json['description']?.toString(),
    );
  }
}