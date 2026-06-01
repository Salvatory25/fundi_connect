import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/service_request.dart';

import 'dart:async';

class BookingProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<ServiceRequest> _bookings = [];
  bool _isLoading = false;
  String? _error;
  StreamSubscription<QuerySnapshot>? _bookingsSubscription;

  List<ServiceRequest> get bookings => _bookings;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchBookings(String userId, {bool isTechnician = false}) async {
    _isLoading = true;
    notifyListeners();

    _bookingsSubscription?.cancel();

    final query = isTechnician
        ? _firestore.collection('bookings').where('technician_id', isEqualTo: userId)
        : _firestore.collection('bookings').where('client_id', isEqualTo: userId);

    _bookingsSubscription = query.snapshots().listen((snapshot) {
      _bookings = snapshot.docs.map((doc) {
        final data = doc.data();
        return ServiceRequest.fromJson({...data, 'id': doc.id});
      }).toList();
      
      // Sort bookings by updatedAt or createdAt desc
      _bookings.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      
      _isLoading = false;
      _error = null;
      notifyListeners();
    }, onError: (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _bookingsSubscription?.cancel();
    super.dispose();
  }

  Future<bool> createBooking(ServiceRequest booking) async {
    _isLoading = true;
    notifyListeners();

    try {
      final docRef = await _firestore.collection('bookings').add(booking.toJson());

      // Notify the technician about the new booking
      await _sendNotification(
        userId: booking.technicianId,
        title: 'New Booking Request',
        message: 'You have a new service request for ${booking.title}. Check your Jobs tab.',
      );

      _bookings.insert(0, ServiceRequest(
        id: docRef.id,
        clientId: booking.clientId,
        technicianId: booking.technicianId,
        categoryId: booking.categoryId,
        title: booking.title,
        description: booking.description,
        location: booking.location,
        preferredDate: booking.preferredDate,
        status: booking.status,
        createdAt: booking.createdAt,
        updatedAt: booking.updatedAt,
      ));

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateBookingStatus(String requestId, String status) async {
    try {
      await _firestore
          .collection('bookings')
          .doc(requestId)
          .update({'status': status, 'updated_at': DateTime.now().toIso8601String()});

      final index = _bookings.indexWhere((b) => b.id == requestId);
      if (index != -1) {
        final old = _bookings[index];
        _bookings[index] = ServiceRequest(
          id: old.id,
          clientId: old.clientId,
          technicianId: old.technicianId,
          categoryId: old.categoryId,
          title: old.title,
          description: old.description,
          location: old.location,
          preferredDate: old.preferredDate,
          status: status,
          createdAt: old.createdAt,
          updatedAt: DateTime.now(),
        );
        notifyListeners();

        // Notify the client about the status change
        String notifTitle;
        String notifMessage;
        switch (status) {
          case 'accepted':
            notifTitle = 'Booking Accepted 🎉';
            notifMessage = 'Your booking for ${old.title} has been accepted by the technician!';
            break;
          case 'completed':
            notifTitle = 'Job Completed ✅';
            notifMessage = 'Your booking for ${old.title} is complete. Please leave a review.';
            break;
          case 'cancelled':
            notifTitle = 'Booking Cancelled';
            notifMessage = 'Your booking for ${old.title} has been cancelled.';
            break;
          default:
            notifTitle = 'Booking Update';
            notifMessage = 'Your booking status has been updated to $status.';
        }
        await _sendNotification(userId: old.clientId, title: notifTitle, message: notifMessage);
      }
      return true;
    } catch (e) {
      debugPrint("Error updating booking status: $e");
      return false;
    }
  }

  Future<void> updateTechnicianLocation(String requestId, double lat, double lng) async {
    try {
      await _firestore.collection('bookings').doc(requestId).update({
        'tech_lat': lat,
        'tech_lng': lng,
        'last_location_update': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint("Error updating technician location: $e");
    }
  }

  Future<void> _sendNotification({
    required String userId,
    required String title,
    required String message,
  }) async {
    try {
      await _firestore.collection('notifications').add({
        'user_id': userId,
        'title': title,
        'message': message,
        'is_read': false,
        'created_at': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Error sending notification: $e');
    }
  }
}
