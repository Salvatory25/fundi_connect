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

      return true;
    } catch (e) {
      _error = e.toString();
      debugPrint("Error sending message: $e");
      notifyListeners();
      return false;
    }
  }
}
