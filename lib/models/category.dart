/// One meal category, e.g. "Seafood" (from /categories.php).
class Category {
  final String id;
  final String name;
  final String thumb;
  final String description;

  const Category({
    required this.id,
    required this.name,
    required this.thumb,
    required this.description,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['idCategory']?.toString() ?? '',
      name: json['strCategory']?.toString() ?? 'Unknown',
      thumb: json['strCategoryThumb']?.toString() ?? '',
      description: json['strCategoryDescription']?.toString() ?? '',
    );
  }
}
