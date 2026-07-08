import 'user.dart';

class Technician {
  final String id;
  final String userId;
  final String specialization;
  final String experience;
  final String description;
  final String location;
  final String city;
  final bool isVerified;
  final double rating;
  final double? latitude;
  final double? longitude;
  final DateTime createdAt;

  // Optional associated User populated via a join/lookup
  User? user;

  Technician({
    required this.id,
    required this.userId,
    required this.specialization,
    required this.experience,
    required this.description,
    required this.location,
    required this.city,
    required this.isVerified,
    required this.rating,
    required this.createdAt,
    this.latitude,
    this.longitude,
    this.user,
  });

  factory Technician.fromJson(Map<String, dynamic> json) {
    return Technician(
      id: (json['technician_id'] ?? json['id'] ?? '').toString(),
      userId: (json['user_id'] ?? json['id'] ?? '').toString(),
      specialization: json['specialization'] ?? json['profession'] ?? '',
      experience: json['experience'] ?? '',
      description: json['description'] ?? json['bio'] ?? '',
      location: json['location'] ?? '',
      city: json['city'] ?? json['district'] ?? '',
      isVerified: json['is_verified'] == 1 || json['is_verified'] == true || json['is_verified'] == 'Yes',
      rating: (json['rating'] ?? 0.0).toDouble(),
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : DateTime.now(),
      latitude: (json['latitude'] ?? json['lat'])?.toDouble(),
      longitude: (json['longitude'] ?? json['lng'])?.toDouble(),
      user: json['user'] != null ? User.fromJson(json['user']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'technician_id': id,
      'user_id': userId,
      'specialization': specialization,
      'experience': experience,
      'description': description,
      'location': location,
      'city': city,
      'is_verified': isVerified ? 'Yes' : 'No',
      'rating': rating,
      'created_at': createdAt.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}

