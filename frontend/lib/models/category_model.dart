class CategoryModel {
  final String id;
  final String name;
  final String iconName;
  final String colorHex;
  final bool isDefault;

  CategoryModel({
    required this.id,
    required this.name,
    this.iconName = 'grid',
    this.colorHex = '#6366F1',
    this.isDefault = false,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] ?? '',
      name: json['name'] ?? 'General',
      iconName: json['icon_name'] ?? 'grid',
      colorHex: json['color_hex'] ?? '#6366F1',
      isDefault: json['is_default'] ?? false,
    );
  }
}
