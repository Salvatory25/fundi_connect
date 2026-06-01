class Document {
  final int id;
  final int technicianId;
  final String documentType;
  final String documentPath;
  final String status; // 'pending', 'approved', 'rejected'
  final DateTime uploadedAt;

  Document({
    required this.id,
    required this.technicianId,
    required this.documentType,
    required this.documentPath,
    required this.status,
    required this.uploadedAt,
  });

  factory Document.fromJson(Map<String, dynamic> json) {
    return Document(
      id: json['document_id'] ?? json['id'],
      technicianId: json['technician_id'],
      documentType: json['document_type'],
      documentPath: json['document_path'],
      status: json['status'] ?? 'pending',
      uploadedAt: json['uploaded_at'] != null 
          ? DateTime.parse(json['uploaded_at']) 
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'document_id': id,
      'technician_id': technicianId,
      'document_type': documentType,
      'document_path': documentPath,
      'status': status,
      'uploaded_at': uploadedAt.toIso8601String(),
    };
  }
}
