import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SosProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  Future<bool> triggerSOS({
    required String userId,
    required String userName,
    required String role,
    required String phone,
    double? latitude,
    double? longitude,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _firestore.collection('sos_alerts').add({
        'user_id': userId,
        'user_name': userName,
        'role': role,
        'phone': phone,
        'latitude': latitude,
        'longitude': longitude,
        'status': 'active', // active, resolved
        'created_at': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      debugPrint("Error triggering SOS: $e");
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Stream<QuerySnapshot> getActiveSOSAlerts() {
    return _firestore
        .collection('sos_alerts')
        .where('status', isEqualTo: 'active')
        .orderBy('created_at', descending: true)
        .snapshots();
  }

  Future<void> resolveSOS(String alertId) async {
    try {
      await _firestore.collection('sos_alerts').doc(alertId).update({
        'status': 'resolved',
        'resolved_at': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint("Error resolving SOS: $e");
    }
  }
}
