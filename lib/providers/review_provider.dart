import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/review.dart';

class ReviewProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<Review> _reviews = [];
  bool _isLoading = false;
  String? _error;

  List<Review> get reviews => _reviews;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchTechnicianReviews(String technicianId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final snapshot = await _firestore
          .collection('reviews')
          .where('technician_id', isEqualTo: technicianId)
          .orderBy('created_at', descending: true)
          .get();

      _reviews = snapshot.docs.map((doc) {
        return Review.fromJson({...doc.data(), 'id': doc.id});
      }).toList();
      _error = null;
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> submitReview(Review review) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _firestore.collection('reviews').add(review.toJson());
      
      // Update the technician's average rating in the technicians collection
      final techDoc = await _firestore.collection('technicians').doc(review.technicianId).get();
      if (techDoc.exists) {
        final currentRating = techDoc.data()?['rating'] ?? 0.0;
        // This is a simplified rating update. A real app would count all reviews.
        // For now we just nudge it.
        await _firestore.collection('technicians').doc(review.technicianId).update({
          'rating': (currentRating + review.rating) / 2,
        });
      }

      await fetchTechnicianReviews(review.technicianId);
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}

