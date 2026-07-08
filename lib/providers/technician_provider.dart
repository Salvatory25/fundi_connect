import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/technician.dart';
import '../models/user.dart';

class TechnicianProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<Technician> _technicians = [];
  bool _isLoading = false;
  String? _error;
  Technician? _selectedTechnician;

  List<Technician> get technicians => _technicians;
  bool get isLoading => _isLoading;
  String? get error => _error;
  Technician? get selectedTechnician => _selectedTechnician;

  List<Technician> get pendingTechnicians =>
      _technicians.where((t) => !t.isVerified).toList();
  List<Technician> get verifiedTechnicians =>
      _technicians.where((t) => t.isVerified).toList();

  Future<void> fetchTechnicians({String? category, String? searchQuery, String? region, String? district}) async {
    _isLoading = true;
    notifyListeners();

    try {
      Query query = _firestore.collection('technicians');

      if (category != null && category != 'All') {
        query = query.where('specialization', isEqualTo: category);
      }

      final snapshot = await query.get();
      
      final futures = snapshot.docs.map((doc) async {
        final data = doc.data() as Map<String, dynamic>;
        final tech = Technician.fromJson({...data, 'id': doc.id});
        if (tech.userId.isNotEmpty) {
          try {
            final userDoc = await _firestore.collection('users').doc(tech.userId).get();
            if (userDoc.exists) {
              tech.user = User.fromJson({...userDoc.data()!, 'id': userDoc.id});
            }
          } catch (e) {
            debugPrint("Error fetching user for tech: $e");
          }
        }
        return tech;
      }).toList();

      _technicians = await Future.wait(futures);

      // Filter by region (location field)
      if (region != null && region.isNotEmpty) {
        _technicians = _technicians
            .where((t) =>
                t.location.toLowerCase().contains(region.toLowerCase()))
            .toList();
      }

      // Filter by district (city field)
      if (district != null && district.isNotEmpty) {
        _technicians = _technicians
            .where((t) =>
                t.city.toLowerCase().contains(district.toLowerCase()))
            .toList();
      }

      // Filter by free-text search query (name, specialization, location)
      if (searchQuery != null && searchQuery.isNotEmpty) {
        _technicians = _technicians
            .where((t) =>
                (t.user?.fullName ?? '')
                    .toLowerCase()
                    .contains(searchQuery.toLowerCase()) ||
                t.specialization
                    .toLowerCase()
                    .contains(searchQuery.toLowerCase()) ||
                t.location
                    .toLowerCase()
                    .contains(searchQuery.toLowerCase()))
            .toList();
      }
      _error = null;
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchTechnicianDetails(String id) async {
    _isLoading = true;
    notifyListeners();

    try {
      final doc = await _firestore.collection('technicians').doc(id).get();
      if (doc.exists) {
        final data = doc.data()!;
        final tech = Technician.fromJson({...data, 'id': doc.id});
        if (tech.userId.isNotEmpty) {
          try {
            final userDoc = await _firestore.collection('users').doc(tech.userId).get();
            if (userDoc.exists) {
              tech.user = User.fromJson({...userDoc.data()!, 'id': userDoc.id});
            }
          } catch (e) {
            debugPrint("Error fetching user details for tech: $e");
          }
        }
        _selectedTechnician = tech;
        _error = null;
      } else {
        _error = 'Technician not found';
      }
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  // Admin Verification Methods
  Future<void> verifyTechnician(String id) async {
    try {
      await _firestore
          .collection('technicians')
          .doc(id)
          .update({'is_verified': true});
          
      // Synchronize status in the users collection to active
      await _firestore
          .collection('users')
          .doc(id)
          .update({'status': 'active'});

      final index = _technicians.indexWhere((t) => t.id == id);
      if (index != -1) {
        _technicians[index] = Technician(
          id: _technicians[index].id,
          userId: _technicians[index].userId,
          specialization: _technicians[index].specialization,
          experience: _technicians[index].experience,
          description: _technicians[index].description,
          location: _technicians[index].location,
          city: _technicians[index].city,
          isVerified: true,
          rating: _technicians[index].rating,
          createdAt: _technicians[index].createdAt,
          latitude: _technicians[index].latitude,
          longitude: _technicians[index].longitude,
          user: _technicians[index].user,
        );
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error verifying technician: $e");
    }
  }

  Future<void> rejectTechnician(String id) async {
    try {
      await _firestore.collection('technicians').doc(id).delete();
      
      // Synchronize status in the users collection to rejected
      await _firestore
          .collection('users')
          .doc(id)
          .update({'status': 'rejected'});

      _technicians.removeWhere((t) => t.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint("Error rejecting technician: $e");
    }
  }

  // Method to register as technician
  Future<bool> registerTechnician(Technician technician) async {
    try {
      await _firestore
          .collection('technicians')
          .doc(technician.userId)
          .set(technician.toJson());
      return true;
    } catch (e) {
      debugPrint("Error registering technician: $e");
      return false;
    }
  }

  Future<void> updateLocation(String technicianId, double lat, double lng) async {
    try {
      await _firestore.collection('technicians').doc(technicianId).update({
        'latitude': lat,
        'longitude': lng,
      });

      final index = _technicians.indexWhere((t) => t.id == technicianId);
      if (index != -1) {
        _technicians[index] = Technician(
          id: _technicians[index].id,
          userId: _technicians[index].userId,
          specialization: _technicians[index].specialization,
          experience: _technicians[index].experience,
          description: _technicians[index].description,
          location: _technicians[index].location,
          city: _technicians[index].city,
          isVerified: _technicians[index].isVerified,
          rating: _technicians[index].rating,
          createdAt: _technicians[index].createdAt,
          latitude: lat,
          longitude: lng,
          user: _technicians[index].user,
        );
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error updating location: $e");
    }
  }
}
