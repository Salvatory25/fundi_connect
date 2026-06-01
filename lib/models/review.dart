class Review {
  final String id;
  final String requestId;
  final String clientId;
  final String technicianId;
  final double rating;
  final String comment;
  final DateTime createdAt;

  Review({
    required this.id,
    required this.requestId,
    required this.clientId,
    required this.technicianId,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: (json['review_id'] ?? json['id'] ?? '').toString(),
      requestId: (json['request_id'] ?? '').toString(),
      clientId: (json['client_id'] ?? '').toString(),
      technicianId: (json['technician_id'] ?? '').toString(),
      rating: (json['rating'] ?? 0.0).toDouble(),
      comment: json['comment'] ?? '',
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'review_id': id,
      'request_id': requestId,
      'client_id': clientId,
      'technician_id': technicianId,
      'rating': rating,
      'comment': comment,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

