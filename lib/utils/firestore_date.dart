import 'package:cloud_firestore/cloud_firestore.dart';

/// Safely parses Firestore Timestamp, ISO String, or returns [fallback].
DateTime parseFirestoreDate(dynamic value, {DateTime? fallback}) {
  if (value == null) return fallback ?? DateTime.now();
  if (value is Timestamp) return value.toDate();
  if (value is String) return DateTime.tryParse(value) ?? (fallback ?? DateTime.now());
  return fallback ?? DateTime.now();
}
