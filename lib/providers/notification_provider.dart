import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/notification.dart';
import '../services/notification_service.dart';

class NotificationProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<NotificationModel> _notifications = [];
  bool _isLoading = false;
  String? _error;
  StreamSubscription<QuerySnapshot>? _realtimeSubscription;

  List<NotificationModel> get notifications => _notifications;
  bool get isLoading => _isLoading;
  String? get error => _error;

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  void startListening(String userId) {
    _isLoading = true;
    _realtimeSubscription?.cancel();
    
    final DateTime listenerStartTime = DateTime.now();
    debugPrint("Started listening to notifications for user: $userId at $listenerStartTime");

    _realtimeSubscription = _firestore
        .collection('notifications')
        .where('user_id', isEqualTo: userId)
        .snapshots()
        .listen((snapshot) {
      final List<NotificationModel> updatedList = [];
      
      for (var doc in snapshot.docs) {
        final data = doc.data();
        final notification = NotificationModel.fromJson({...data, 'id': doc.id});
        updatedList.add(notification);
      }

      // Sort by created_at descending
      updatedList.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      // Check for newly added documents to trigger local notification
      for (var change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.added) {
          final data = change.doc.data();
          if (data != null) {
            final notification = NotificationModel.fromJson({...data, 'id': change.doc.id});
            final isRead = data['is_read'] == 1 || data['is_read'] == true || data['is_read'] == 'Yes';
            
            // Only notify if notification is new and unread
            if (notification.createdAt.isAfter(listenerStartTime) && !isRead) {
              NotificationService.showNotification(
                id: change.doc.id.hashCode,
                title: notification.title,
                body: notification.message,
              );
            }
          }
        }
      }

      _notifications = updatedList;
      _isLoading = false;
      _error = null;
      notifyListeners();
    }, onError: (e) {
      _isLoading = false;
      _error = e.toString();
      debugPrint("Error in notifications stream: $e");
      notifyListeners();
    });
  }

  void stopListening() {
    _realtimeSubscription?.cancel();
    _realtimeSubscription = null;
    debugPrint("Stopped listening to notifications.");
  }

  Future<void> fetchNotifications(String userId) async {
    // Keep for backward compatibility but route to startListening
    startListening(userId);
  }

  Future<void> markAsRead(String notificationId) async {
    try {
      await _firestore
          .collection('notifications')
          .doc(notificationId)
          .update({'is_read': true});
      
      final index = _notifications.indexWhere((n) => n.id == notificationId);
      if (index != -1) {
        final old = _notifications[index];
        _notifications[index] = NotificationModel(
          id: old.id,
          userId: old.userId,
          title: old.title,
          message: old.message,
          isRead: true,
          createdAt: old.createdAt,
        );
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error marking notification as read: $e");
    }
  }

  Future<void> markChatNotificationsAsRead(String currentUserId, String otherUserId) async {
    try {
      final unreadDocs = await _firestore
          .collection('notifications')
          .where('user_id', isEqualTo: currentUserId)
          .where('sender_id', isEqualTo: otherUserId)
          .where('type', isEqualTo: 'chat')
          .get();

      final batch = _firestore.batch();
      bool hasUpdates = false;
      for (var doc in unreadDocs.docs) {
        final data = doc.data();
        final isRead = data['is_read'] == 1 || data['is_read'] == true || data['is_read'] == 'Yes';
        if (!isRead) {
          batch.update(doc.reference, {'is_read': true});
          hasUpdates = true;
        }
      }
      if (hasUpdates) {
        await batch.commit();
      }
    } catch (e) {
      debugPrint("Error marking chat notifications as read: $e");
    }
  }

  // Method to send notification (usually from backend, but kept for UI triggers)
  Future<void> sendNotification(NotificationModel notification) async {
    try {
      await _firestore.collection('notifications').add(notification.toJson());
    } catch (e) {
      debugPrint("Error sending notification: $e");
    }
  }

  @override
  void dispose() {
    stopListening();
    super.dispose();
  }
}

