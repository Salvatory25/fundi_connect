class User {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String? password; // Kept nullable for security, might not be fetched
  final String role; // 'client', 'technician', 'admin'
  final String? profilePicture;
  final String status;
  final DateTime createdAt;

  User({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    this.password,
    required this.role,
    this.profilePicture,
    required this.status,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: (json['user_id'] ?? json['id'] ?? '').toString(),
      fullName: json['full_name'] ?? json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      password: json['password'],
      role: json['role'] ?? 'client',
      profilePicture: json['profile_picture'] ?? json['profile_image'],
      status: json['status'] ?? 'active',
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': id,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'password': password,
      'role': role,
      'profile_picture': profilePicture,
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
