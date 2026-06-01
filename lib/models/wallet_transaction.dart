import '../utils/firestore_date.dart';

class WalletTransaction {
  final String id;
  final String userId;
  final String? requestId;
  final double amount;
  final String type; // 'deposit', 'withdrawal', 'payment', 'earnings'
  final String status; // 'pending', 'completed', 'failed'
  final String reference;
  final DateTime createdAt;

  WalletTransaction({
    required this.id,
    required this.userId,
    this.requestId,
    required this.amount,
    required this.type,
    required this.status,
    required this.reference,
    required this.createdAt,
  });

  factory WalletTransaction.fromJson(Map<String, dynamic> json) {
    return WalletTransaction(
      id: (json['transaction_id'] ?? json['id'] ?? '').toString(),
      userId: (json['user_id'] ?? json['userId'] ?? '').toString(),
      requestId: json['request_id']?.toString(),
      amount: (json['amount'] ?? 0.0).toDouble(),
      type: json['type'] ?? '',
      status: json['status'] ?? 'pending',
      reference: json['reference'] ?? '',
      createdAt: parseFirestoreDate(json['created_at'] ?? json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'transaction_id': id,
      'user_id': userId,
      'request_id': requestId,
      'amount': amount,
      'type': type,
      'status': status,
      'reference': reference,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
