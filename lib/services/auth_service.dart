import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AppException implements Exception {
  final String message;
  AppException(this.message);
  @override
  String toString() => message;
}

// Turns any error into a short message that can be shown to the user.
String errorText(Object e) {
  if (e is AppException) return e.message;
  if (e is TimeoutException) {
    return 'The request took too long. Please check your internet connection.';
  }
  if (e is FirebaseAuthException) {
    switch (e.code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
      case 'invalid-login-credentials':
        return 'Wrong email or password.';
      case 'invalid-email':
        return 'Enter a valid email address.';
      case 'email-already-in-use':
        return 'This email is already registered. Please log in.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'network-request-failed':
        return 'No internet connection. Please check your network.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      default:
        return e.message ?? e.code;
    }
  }
  if (e is FirebaseException) {
    if (e.code == 'permission-denied') {
      return 'Permission denied by the Firestore rules.';
    }
    if (e.code == 'unavailable') {
      return 'No internet connection. Please check your network.';
    }
    return e.message ?? e.code;
  }
  return e.toString();
}

// Login, register and logout (Firebase Authentication).
// The role (Student / Supervisor) is saved in Firestore under users/{uid}.
class AuthService {
  static FirebaseAuth get _auth => FirebaseAuth.instance;
  static FirebaseFirestore get _db => FirebaseFirestore.instance;

  static User? get currentUser => _auth.currentUser;

  // Returns '' instead of crashing when Firebase is not started (for example in unit tests).
  static String get currentEmail {
    try {
      return (FirebaseAuth.instance.currentUser?.email ?? '').toLowerCase();
    } catch (_) {
      return '';
    }
  }

  static Future<void> register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    try {
      await _db.collection('users').doc(cred.user!.uid).set({
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
        'role': role,
        'createdAt': FieldValue.serverTimestamp(),
      }).timeout(const Duration(seconds: 15));
    } catch (e) {
      // Do not leave an account without a role behind.
      await cred.user!.delete();
      rethrow;
    }
    await _auth.signOut();
  }

  // Returns the role of the account after checking it matches the selected role.
  static Future<String> login({
    required String email,
    required String password,
    required String role,
  }) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final doc = await _db
        .collection('users')
        .doc(cred.user!.uid)
        .get()
        .timeout(const Duration(seconds: 15));
    final saved = doc.data()?['role'] as String?;
    if (saved == null) {
      await _auth.signOut();
      throw AppException('Account data not found. Please register again.');
    }
    if (saved != role) {
      await _auth.signOut();
      throw AppException('This account is registered as $saved. Select "$saved" and try again.');
    }
    return saved;
  }

  static Future<String?> currentRole() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    final doc = await _db.collection('users').doc(user.uid).get();
    return doc.data()?['role'] as String?;
  }

  static Future<void> logout() => _auth.signOut();
}
