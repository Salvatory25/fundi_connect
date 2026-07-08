import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/technician.dart';
import '../models/user.dart';

class WishlistProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<Technician> _favoriteTechnicians = [];
  Set<String> _favoriteIds = {};
  bool _isLoading = false;
  String? _error;

  List<Technician> get favoriteTechnicians => _favoriteTechnicians;
  Set<String> get favoriteIds => _favoriteIds;
  bool get isLoading => _isLoading;
  String? get error => _error;

  bool isFavorite(String technicianId) {
    return _favoriteIds.contains(technicianId);
  }

  Future<void> fetchFavorites(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('favorites')
          .get();

      final ids = snapshot.docs.map((doc) => doc.id).toSet();
      _favoriteIds = ids;

      if (ids.isEmpty) {
        _favoriteTechnicians = [];
      } else {
        // Fetch technician profiles for each favorited ID
        final List<Technician> techs = [];
        for (var techId in ids) {
          final doc = await _firestore.collection('technicians').doc(techId).get();
          if (doc.exists) {
            final tech = Technician.fromJson({...doc.data()!, 'id': doc.id});
            // Fetch User details for the technician
            if (tech.userId.isNotEmpty) {
              final userDoc = await _firestore.collection('users').doc(tech.userId).get();
              if (userDoc.exists) {
                tech.user = User.fromJson({...userDoc.data()!, 'id': userDoc.id});
              }
            }
            techs.add(tech);
          }
        }
        _favoriteTechnicians = techs;
      }
    } catch (e) {
      _error = e.toString();
      debugPrint("Error fetching favorites: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> toggleFavorite(String userId, String technicianId) async {
    final currentlyFavorite = isFavorite(technicianId);
    
    try {
      final docRef = _firestore
          .collection('users')
          .doc(userId)
          .collection('favorites')
          .doc(technicianId);

      if (currentlyFavorite) {
        // Remove from Firestore
        await docRef.delete();
        _favoriteIds.remove(technicianId);
        _favoriteTechnicians.removeWhere((t) => t.id == technicianId);
      } else {
        // Add to Firestore
        await docRef.set({
          'addedAt': FieldValue.serverTimestamp(),
        });
        _favoriteIds.add(technicianId);
        
        // Fetch and append the technician details immediately
        final doc = await _firestore.collection('technicians').doc(technicianId).get();
        if (doc.exists) {
          final tech = Technician.fromJson({...doc.data()!, 'id': doc.id});
          if (tech.userId.isNotEmpty) {
            final userDoc = await _firestore.collection('users').doc(tech.userId).get();
            if (userDoc.exists) {
              tech.user = User.fromJson({...userDoc.data()!, 'id': userDoc.id});
            }
          }
          _favoriteTechnicians.add(tech);
        }
      }
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint("Error toggling favorite: $e");
      return false;
    }
  }
}
