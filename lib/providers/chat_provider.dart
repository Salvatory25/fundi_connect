import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/message.dart';

class ChatProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final List<Message> _messages = [];
  bool _isLoading = false;
  String? _error;

  List<Message> get messages => _messages;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Stream<List<Message>> getMessageStream(String senderId, String receiverId) {
    final List<String> ids = [senderId, receiverId];
    ids.sort();
    final String chatId = ids.join('_');

    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('created_at', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Message.fromJson({...doc.data(), 'id': doc.id});
      }).toList();
    });
  }

  Future<void> fetchMessages(String senderId, String receiverId) async {
    _isLoading = true;
    notifyListeners();
    // Streams are used in the UI, this is just for state consistency if needed.
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> sendMessage({
    required String senderId,
    required String receiverId,
    required String content,
    String? requestId,
  }) async {
    try {
      final List<String> ids = [senderId, receiverId];
      ids.sort();
      final String chatId = ids.join('_');

      final messageData = {
        'sender_id': senderId,
        'receiver_id': receiverId,
        'content': content,
        'request_id': requestId,
        'created_at': FieldValue.serverTimestamp(),
        'is_read': false,
      };

      await _firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .add(messageData);

      await _firestore.collection('chats').doc(chatId).set({
        'last_message': content,
        'last_updated': FieldValue.serverTimestamp(),
        'participants': [senderId, receiverId],
      }, SetOptions(merge: true));

      // Get sender name to show in the notification
      String senderName = "New Message";
      try {
        final senderDoc = await _firestore.collection('users').doc(senderId).get();
        if (senderDoc.exists) {
          senderName = senderDoc.data()?['full_name'] ?? 'User';
        }
      } catch (e) {
        debugPrint("Error fetching sender name for notification: $e");
      }

      // Create notification document for the receiver
      await _firestore.collection('notifications').add({
        'user_id': receiverId,
        'sender_id': senderId,
        'type': 'chat',
        'title': senderName,
        'message': content,
        'is_read': false,
        'created_at': FieldValue.serverTimestamp(),
      });

      return true;
    } catch (e) {
      _error = e.toString();
      debugPrint("Error sending message: $e");
      notifyListeners();
      return false;
    }
  }

  Future<void> markMessagesAsRead(String currentUserId, String otherUserId) async {
    final List<String> ids = [currentUserId, otherUserId];
    ids.sort();
    final String chatId = ids.join('_');

    try {
      final unreadDocs = await _firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .where('receiver_id', isEqualTo: currentUserId)
          .where('is_read', isEqualTo: false)
          .get();

      if (unreadDocs.docs.isNotEmpty) {
        final batch = _firestore.batch();
        for (var doc in unreadDocs.docs) {
          batch.update(doc.reference, {'is_read': true});
        }
        await batch.commit();
      }
    } catch (e) {
      debugPrint("Error marking messages as read: $e");
    }
  }
}
