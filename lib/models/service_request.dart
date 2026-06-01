import '../utils/firestore_date.dart';

class ServiceRequest {
  final String id;
  final String clientId;
  final String technicianId;
  final String categoryId;
  final String title;
  final String description;
  final String location;
  final DateTime preferredDate;
  final String status; // 'pending', 'accepted', 'completed', 'cancelled'
  final double? techLat;
  final double? techLng;
  final DateTime createdAt;
  final DateTime updatedAt;

  ServiceRequest({
    required this.id,
    required this.clientId,
    required this.technicianId,
    required this.categoryId,
    required this.title,
    required this.description,
    required this.location,
    required this.preferredDate,
    required this.status,
    this.techLat,
    this.techLng,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ServiceRequest.fromJson(Map<String, dynamic> json) {
    final idVal = (json['id'] ?? '').toString();
    final reqIdVal = (json['request_id'] ?? '').toString();
    final finalId = idVal.isNotEmpty ? idVal : (reqIdVal.isNotEmpty ? reqIdVal : '');

    return ServiceRequest(
      id: finalId,
      clientId: (json['client_id'] ?? json['customer_id'] ?? '').toString(),
      technicianId: (json['technician_id'] ?? '').toString(),
      categoryId: (json['category_id'] ?? '').toString(),
      title: json['title'] ?? json['service_type'] ?? '',
      description: json['description'] ?? '',
      location: json['location'] ?? '',
      preferredDate: parseFirestoreDate(
        json['preferred_date'] ?? json['scheduled_date'],
      ),
      status: json['status'] ?? 'pending',
      techLat: json['tech_lat']?.toDouble(),
      techLng: json['tech_lng']?.toDouble(),
      createdAt: parseFirestoreDate(json['created_at']),
      updatedAt: parseFirestoreDate(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'request_id': id,
      'client_id': clientId,
      'technician_id': technicianId,
      'category_id': categoryId,
      'title': title,
      'description': description,
      'location': location,
      'preferred_date': preferredDate.toIso8601String(),
      'status': status,
      if (techLat != null) 'tech_lat': techLat,
      if (techLng != null) 'tech_lng': techLng,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
