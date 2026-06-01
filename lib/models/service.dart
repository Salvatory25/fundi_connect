 class ServiceCategory {
  final int id;
  final String name;
  final String icon;
  final String description;
  final int technicianCount;

  ServiceCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.description,
    required this.technicianCount,
  });

  factory ServiceCategory.fromJson(Map<String, dynamic> json) {
    return ServiceCategory(
      id: json['id'],
      name: json['name'],
      icon: json['icon'],
      description: json['description'],
      technicianCount: json['technician_count'],
    );
  }
}
