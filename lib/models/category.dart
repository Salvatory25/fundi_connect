class Category {
  final String id;
  final String categoryName;
  final String description;
  final DateTime createdAt;

  Category({
    required this.id,
    required this.categoryName,
    required this.description,
    required this.createdAt,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: (json['category_id'] ?? json['id'] ?? '').toString(),
      categoryName: json['category_name'] ?? json['name'] ?? '',
      description: json['description'] ?? '',
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category_id': id,
      'category_name': categoryName,
      'description': description,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

