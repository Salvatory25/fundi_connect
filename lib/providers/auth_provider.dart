import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class AuthProvider extends ChangeNotifier {
  final auth.FirebaseAuth _firebaseAuth = auth.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Toggle for local demo mode. MUST be false for production release.
  static const bool _isDemoMode = true;

  User? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  User? get currentUser => _currentUser;
  String? get userRole => _currentUser?.role;
  String? get userId => _currentUser?.id;
  String? get userName => _currentUser?.fullName;
  String? get userEmail => _currentUser?.email;
  String? get errorMessage => _errorMessage;
  bool? get isVerified => _currentUser?.status == 'active';
  bool get isLoading => _isLoading;
  
  bool get isEmailVerified {
    final firebaseUser = _firebaseAuth.currentUser;
    if (firebaseUser == null) return false;
    
    // Bypass verification for demo accounts
    if (_isDemoMode && firebaseUser.email != null && firebaseUser.email!.endsWith('@demo.com')) {
      return true;
    }
    return firebaseUser.emailVerified;
  }

  bool get isTechnician => _currentUser?.role == 'technician';
  bool get isClient => _currentUser?.role == 'client';
  bool get isAdmin => _currentUser?.role == 'admin';

  AuthProvider() {
    _checkCurrentUser();
  }

  Future<void> _checkCurrentUser() async {
    final firebaseUser = _firebaseAuth.currentUser;
    if (firebaseUser != null) {
      await fetchUserData(firebaseUser.uid);
      if (_currentUser?.status == 'suspended') {
        await logout();
        return;
      }
      
      // Update FCM token on launch/restore session
      try {
        String? token = await FirebaseMessaging.instance.getToken();
        if (token != null) {
          await _firestore.collection('users').doc(firebaseUser.uid).update({'fcm_token': token});
        }
      } catch (e) {
        debugPrint("Failed to update FCM token on session restore: $e");
      }
    }
  }

  Future<void> _syncToPrefs(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_id', user.id);
    await prefs.setString('user_name', user.fullName);
    await prefs.setString('user_email', user.email);
    await prefs.setString('user_role', user.role);
    await prefs.setString('user_status', user.status);
    await prefs.setString('auth_token', user.id); // Using UID as token for now
  }

  Future<void> _clearPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_id');
    await prefs.remove('user_name');
    await prefs.remove('user_email');
    await prefs.remove('user_role');
    await prefs.remove('user_status');
    await prefs.remove('auth_token');
  }

  Future<void> fetchUserData(String uid) async {
    _isLoading = true;
    notifyListeners();
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        _currentUser = User.fromJson({...doc.data()!, 'id': doc.id});
        await _syncToPrefs(_currentUser!);
      }
    } catch (e) {
      debugPrint("Error fetching user data: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final result = await _firebaseAuth.signInWithEmailAndPassword(
          email: email, password: password);
      if (result.user != null) {
        await fetchUserData(result.user!.uid);
        if (_currentUser?.status == 'suspended') {
          _errorMessage = 'Your account has been suspended by the administrator.';
          await logout();
          return false;
        }
        try {
          String? token = await FirebaseMessaging.instance.getToken();
          if (token != null) {
            await _firestore.collection('users').doc(result.user!.uid).update({'fcm_token': token});
          }
        } catch (e) {
          debugPrint("Failed to update FCM token on login: $e");
        }
        return true;
      }
      _errorMessage = 'Login failed. Please check your credentials.';
      return false;
    } catch (e) {
      debugPrint("Login error: $e");
      
      // Auto-register demo accounts on first login attempt if they don't exist
      if (_isDemoMode) {
        final emailLower = email.trim().toLowerCase();
        if (emailLower == 'admin@demo.com' && password == 'password123') {
          try {
            final registered = await register(
              email: email,
              password: password,
              fullName: 'Admin User',
              phone: '+255 111 222 333',
              role: 'admin',
            );
            if (registered) return true;
          } catch (regError) {
            debugPrint("Auto-register admin failed: $regError");
          }
        } else if (emailLower == 'tech@demo.com' && password == 'password123') {
          try {
            final registered = await register(
              email: email,
              password: password,
              fullName: 'Tech User',
              phone: '+255 222 333 444',
              role: 'technician',
            );
            if (registered && _currentUser != null) {
              // Also register in technicians collection
              final techData = {
                'technician_id': _currentUser!.id,
                'user_id': _currentUser!.id,
                'specialization': 'Electrical',
                'experience': '5 years',
                'description': 'Senior electrical installer and maintenance expert.',
                'location': 'Dar es Salaam',
                'is_verified': true,
                'rating': 4.8,
                'created_at': DateTime.now().toIso8601String(),
              };
              await _firestore.collection('technicians').doc(_currentUser!.id).set(techData);
              return true;
            }
          } catch (regError) {
            debugPrint("Auto-register technician failed: $regError");
          }
        } else if (emailLower == 'client@demo.com' && password == 'password123') {
          try {
            final registered = await register(
              email: email,
              password: password,
              fullName: 'John Client',
              phone: '+255 333 444 555',
              role: 'client',
            );
            if (registered) return true;
          } catch (regError) {
            debugPrint("Auto-register client failed: $regError");
          }
        }
      }
      
      String errorMsg = e.toString();
      if (errorMsg.contains('user-not-found') || errorMsg.contains('wrong-password') || errorMsg.contains('invalid-credential')) {
        _errorMessage = 'Invalid email or password.';
      } else if (errorMsg.contains('user-disabled')) {
        _errorMessage = 'This account has been disabled.';
      } else {
        _errorMessage = 'Login failed. Please check your network connection.';
      }
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> register({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    required String role,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final result = await _firebaseAuth.createUserWithEmailAndPassword(
          email: email, password: password);
      
      if (result.user != null) {
        final newUser = User(
          id: result.user!.uid,
          fullName: fullName,
          email: email,
          phone: phone,
          role: role,
          status: role == 'technician' ? 'pending' : 'active',
          createdAt: DateTime.now(),
        );

        // Don't await these to drastically speed up registration time (perceived performance)
        // Firestore updates the local cache immediately before syncing to the cloud.
        _firestore.collection('users').doc(result.user!.uid).set(newUser.toJson());
        
        try {
          String? token = await FirebaseMessaging.instance.getToken();
          if (token != null) {
            _firestore.collection('users').doc(result.user!.uid).update({'fcm_token': token});
          }
        } catch (e) {
          debugPrint("Failed to update FCM token on register: $e");
        }
        
        // Send verification email if not a demo account
        if (!_isDemoMode || !email.trim().toLowerCase().endsWith('@demo.com')) {
          try {
            await result.user!.sendEmailVerification();
          } catch (e) {
            debugPrint("Failed to send email verification during registration: $e");
          }
        }
        
        _currentUser = newUser;
        _syncToPrefs(newUser);
        return true;
      }
      _errorMessage = 'Registration failed.';
      return false;
    } catch (e) {
      debugPrint("Registration error: $e");
      String errorMsg = e.toString();
      if (errorMsg.contains('email-already-in-use')) {
        _errorMessage = 'The email address is already in use by another account.';
      } else if (errorMsg.contains('weak-password')) {
        _errorMessage = 'The password is too weak.';
      } else {
        _errorMessage = 'Registration failed. Please try again.';
      }
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _firebaseAuth.signOut();
    await _clearPrefs();
    _currentUser = null;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
    } catch (e) {
      debugPrint("Password reset error: $e");
      rethrow;
    }
  }

  Future<void> sendVerificationEmail() async {
    final firebaseUser = _firebaseAuth.currentUser;
    if (firebaseUser != null) {
      await firebaseUser.sendEmailVerification();
    }
  }

  Future<void> reloadUser() async {
    final firebaseUser = _firebaseAuth.currentUser;
    if (firebaseUser != null) {
      await firebaseUser.reload();
      notifyListeners();
    }
  }

  // Kept for backward compatibility but using Firestore
  void updateUserData(Map<String, dynamic> data) async {
    if (_currentUser == null) return;
    try {
      await _firestore.collection('users').doc(_currentUser!.id).update(data);
      await fetchUserData(_currentUser!.id);
    } catch (e) {
      debugPrint("Error updating user data: $e");
    }
  }
}

