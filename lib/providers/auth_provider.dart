import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/address.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  User? _firebaseUser;
  String? _userId;

  String _name = '';
  String? _email;
  String _phone = '';
  List<Address> _addresses = [];

  bool _isLoading = false;

  AuthProvider() {
    _auth.authStateChanges().listen(_onAuthChanged);
  }

  // getters
  String? get userId => _userId;
  String get name => _name;
  String get email => _email ?? '';
  String get phone => _phone;
  List<Address> get addresses => List.unmodifiable(_addresses);
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _firebaseUser != null;

  void _onAuthChanged(User? user) {
    _firebaseUser = user;
    _userId = user?.uid;
    _email = user?.email;
    _phone = user?.phoneNumber ?? _phone;
    _name = user?.displayName ?? _name;
    if (_userId != null) _loadUserProfile();
    notifyListeners();
  }

  Future<void> _loadUserProfile() async {
    final uid = _userId;
    if (uid == null) return;
    try {
      final docRef = FirebaseFirestore.instance.collection('users').doc(uid);
      final snap = await docRef.get();
      if (snap.exists) {
        final data = snap.data()!;
        _name = (data['name'] ?? '').toString();
        _email = data['email']?.toString();
        _phone = (data['phone'] ?? '').toString();
        final rawAddresses = data['addresses'] as List<dynamic>? ?? [];
        _addresses = rawAddresses.whereType<Map<String, dynamic>>().map((m) => Address.fromMap(m)).toList();
      } else {
        await docRef.set({
          'name': _name,
          'email': _email,
          'phone': _phone,
          'createdAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
        _addresses = [];
      }
    } catch (e) {
      debugPrint('AuthProvider._loadUserProfile error: $e');
    } finally {
      notifyListeners();
    }
  }

  Future<void> updateUserProfile(String name, String email, String phone, {String? address}) async {
    final uid = _userId;
    if (uid == null) throw Exception('Not authenticated');
    _isLoading = true;
    notifyListeners();
    try {
      final docRef = FirebaseFirestore.instance.collection('users').doc(uid);
      await docRef.set({
        'name': name,
        'email': email,
        'phone': phone,
        if (address != null) 'address': address,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      _name = name;
      _email = email;
      _phone = phone;
      notifyListeners();
    } catch (e) {
      debugPrint('AuthProvider.updateUserProfile error: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addAddress(Address a) async {
    final uid = _userId;
    if (uid == null) throw Exception('Not authenticated');
    _addresses.add(a);
    notifyListeners();
    try {
      final docRef = FirebaseFirestore.instance.collection('users').doc(uid);
      await docRef.set({
        'addresses': _addresses.map((e) => e.toMap()).toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('AuthProvider.addAddress error: $e');
      rethrow;
    }
  }

  Future<void> updateAddress(Address a) async {
    final uid = _userId;
    if (uid == null) throw Exception('Not authenticated');
    final idx = _addresses.indexWhere((x) => x.id == a.id);
    if (idx >= 0) _addresses[idx] = a;
    notifyListeners();
    try {
      final docRef = FirebaseFirestore.instance.collection('users').doc(uid);
      await docRef.set({
        'addresses': _addresses.map((e) => e.toMap()).toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('AuthProvider.updateAddress error: $e');
      rethrow;
    }
  }

  Future<void> removeAddress(String id) async {
    final uid = _userId;
    if (uid == null) throw Exception('Not authenticated');
    _addresses.removeWhere((x) => x.id == id);
    notifyListeners();
    try {
      final docRef = FirebaseFirestore.instance.collection('users').doc(uid);
      await docRef.set({
        'addresses': _addresses.map((e) => e.toMap()).toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('AuthProvider.removeAddress error: $e');
      rethrow;
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();
    try {
      await _auth.signOut();
      _firebaseUser = null;
      _userId = null;
      _name = '';
      _email = null;
      _phone = '';
      _addresses = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Email/password sign-in
  Future<void> loginWithEmail(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      final cred = await _auth.signInWithEmailAndPassword(email: email, password: password);
      _firebaseUser = cred.user;
      _userId = _firebaseUser?.uid;
      if (_userId != null) await _loadUserProfile();
    } on FirebaseAuthException catch (e) {
      debugPrint('loginWithEmail failed: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Start phone login (verifyPhoneNumber). onCodeSent and onError callbacks match your UI usage.
  Future<void> loginWithPhone(
    String phoneNumber,
    void Function(String verificationId, int? resendToken) onCodeSent,
    void Function(FirebaseAuthException error) onError,
  ) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        timeout: const Duration(seconds: 60),
        verificationCompleted: (PhoneAuthCredential credential) async {
          // Auto-retrieval: sign in directly
          final cred = await _auth.signInWithCredential(credential);
          _firebaseUser = cred.user;
          _userId = _firebaseUser?.uid;
          if (_userId != null) await _loadUserProfile();
        },
        verificationFailed: (FirebaseAuthException e) {
          debugPrint('Phone verification failed: $e');
          onError(e);
        },
        codeSent: (String verificationId, int? resendToken) {
          onCodeSent(verificationId, resendToken);
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          // nothing to do here in most cases
        },
      );
    } catch (e) {
      debugPrint('loginWithPhone error: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Verify SMS code and sign in
  Future<void> signInWithSmsCode(String verificationId, String smsCode) async {
    _isLoading = true;
    notifyListeners();
    try {
      final credential = PhoneAuthProvider.credential(verificationId: verificationId, smsCode: smsCode);
      final cred = await _auth.signInWithCredential(credential);
      _firebaseUser = cred.user;
      _userId = _firebaseUser?.uid;
      if (_userId != null) await _loadUserProfile();
    } on FirebaseAuthException catch (e) {
      debugPrint('signInWithSmsCode failed: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Create a new user with email & password
  Future<void> signupWithEmail(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      _firebaseUser = cred.user;
      _userId = _firebaseUser?.uid;
      // Ensure a users doc exists (load/create)
      if (_userId != null) await _loadUserProfile();
    } on FirebaseAuthException catch (e) {
      debugPrint('signupWithEmail failed: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}