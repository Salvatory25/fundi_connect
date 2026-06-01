import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/wallet_transaction.dart';

class WalletProvider extends ChangeNotifier {
  List<WalletTransaction> _transactions = [];
  double _balance = 0.0;
  bool _isLoading = false;

  List<WalletTransaction> get transactions => _transactions;
  double get balance => _balance;
  bool get isLoading => _isLoading;

  Future<void> fetchWalletData(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('transactions')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      _transactions = snapshot.docs.map((doc) => 
        WalletTransaction.fromJson({...doc.data(), 'id': doc.id})
      ).toList();

      _balance = 0;
      for (var tx in _transactions) {
        if (tx.type == 'deposit' || tx.type == 'earnings') {
          _balance += tx.amount;
        } else if (tx.type == 'withdrawal' || tx.type == 'payment') {
          _balance -= tx.amount;
        }
      }
    } catch (e) {
      debugPrint('Error fetching wallet: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchWithdrawals() async {
    _isLoading = true;
    notifyListeners();

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('transactions')
          .where('type', isEqualTo: 'withdrawal')
          .get();

      _transactions = snapshot.docs.map((doc) => 
        WalletTransaction.fromJson({...doc.data(), 'id': doc.id})
      ).toList();
    } catch (e) {
      debugPrint('Error fetching withdrawals: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> updateTransactionStatus(String transactionId, String status) async {
    try {
      await FirebaseFirestore.instance
          .collection('transactions')
          .doc(transactionId)
          .update({'status': status});
      
      final index = _transactions.indexWhere((t) => t.id == transactionId);
      if (index != -1) {
        final old = _transactions[index];
        _transactions[index] = WalletTransaction(
          id: old.id,
          userId: old.userId,
          requestId: old.requestId,
          amount: old.amount,
          type: old.type,
          status: status,
          reference: old.reference,
          createdAt: old.createdAt,
        );
        notifyListeners();
      }
      return true;
    } catch (e) {
      debugPrint("Error updating transaction status: $e");
      return false;
    }
  }

  Future<bool> deposit(String userId, double amount) async {
    try {
      final txRef = 'DEP-${DateTime.now().millisecondsSinceEpoch}';
      final txData = {
        'userId': userId,
        'amount': amount,
        'type': 'deposit',
        'status': 'completed',
        'reference': txRef,
        'createdAt': FieldValue.serverTimestamp(),
      };
      
      await FirebaseFirestore.instance.collection('transactions').add(txData);
      
      await fetchWalletData(userId);
      return true;
    } catch (e) {
      debugPrint("Error making deposit: $e");
      return false;
    }
  }

  Future<bool> requestWithdrawal(String userId, double amount) async {
    try {
      if (amount > _balance) {
        debugPrint("Insufficient balance");
        return false;
      }
      
      final txRef = 'WTH-${DateTime.now().millisecondsSinceEpoch}';
      final txData = {
        'userId': userId,
        'amount': amount,
        'type': 'withdrawal',
        'status': 'pending',
        'reference': txRef,
        'createdAt': FieldValue.serverTimestamp(),
      };
      
      await FirebaseFirestore.instance.collection('transactions').add(txData);
      
      await fetchWalletData(userId);
      return true;
    } catch (e) {
      debugPrint("Error requesting withdrawal: $e");
      return false;
    }
  }
}
