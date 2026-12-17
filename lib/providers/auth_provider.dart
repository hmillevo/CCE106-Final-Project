import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Authentication provider backed by Firebase Auth, Google Sign-In,
/// and Firestore role separation (`customer` vs `owner`).
class AuthProvider extends ChangeNotifier {
  static const String roleCustomer = 'customer';
  static const String roleOwner = 'owner';

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  bool _isOwner = false;
  String? _errorMessage;

  User? get currentUser => _auth.currentUser;
  bool get isLoggedIn => _auth.currentUser != null;
  bool get isOwner => _isOwner;
  String get userName => _auth.currentUser?.displayName ?? '';
  String get userEmail => _auth.currentUser?.email ?? '';
  String get userId => _auth.currentUser?.uid ?? '';
  String? get errorMessage => _errorMessage;

  // ── Customer Authentication ───────────────────────────────────────────────

  /// Email/Password Sign-In for customers. Returns null on success, error message on failure.
  Future<String?> signInCustomerWithEmail(String email, String password) {
    return _signInWithEmail(
      email: email,
      password: password,
      expectedRole: roleCustomer,
    );
  }

  /// Customer Account Creation with Email & Password. Returns null on success, error on failure.
  Future<String?> registerCustomer({
    required String name,
    required String email,
    required String password,
  }) {
    return _registerWithEmail(
      name: name,
      email: email,
      password: password,
      role: roleCustomer,
    );
  }

  /// Google Sign-In for customers. Returns true on success, false if cancelled/error.
  Future<bool> signInCustomerWithGoogle() {
    return _signInWithGoogleForRole(roleCustomer);
  }

  // ── Owner Authentication ──────────────────────────────────────────────────

  /// Email/Password Sign-In for owners. Returns null on success, error message on failure.
  Future<String?> signInOwnerWithEmail(String email, String password) {
    return _signInWithEmail(
      email: email,
      password: password,
      expectedRole: roleOwner,
    );
  }

  /// Owner Account Creation with Email & Password. Returns null on success, error on failure.
  Future<String?> registerOwner({
    required String name,
    required String email,
    required String password,
  }) {
    return _registerWithEmail(
      name: name,
      email: email,
      password: password,
      role: roleOwner,
    );
  }

  /// Google Sign-In for owners. Returns true on success, false if cancelled/error.
  Future<bool> signInOwnerWithGoogle() {
    return _signInWithGoogleForRole(roleOwner);
  }

  // ── Shared Auth Helpers ───────────────────────────────────────────────────

  Future<String?> _signInWithEmail({
    required String email,
    required String password,
    required String expectedRole,
  }) async {
    _errorMessage = null;
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user;
      if (user == null) {
        _errorMessage = 'Login failed. Please try again.';
        notifyListeners();
        return _errorMessage;
      }

      final roleError = await _verifyAndSyncRole(user, expectedRole);
      if (roleError != null) {
        _errorMessage = roleError;
        notifyListeners();
        return roleError;
      }

      _isOwner = expectedRole == roleOwner;
      notifyListeners();
      return null;
    } on FirebaseAuthException catch (e) {
      final msg = switch (e.code) {
        'user-not-found' || 'invalid-credential' => 'Invalid email or password.',
        'wrong-password' => 'Incorrect password.',
        'invalid-email' => 'Invalid email address.',
        'user-disabled' => 'This account has been disabled.',
        _ => e.message ?? 'Login failed.',
      };
      _errorMessage = msg;
      notifyListeners();
      return msg;
    } catch (e) {
      _errorMessage = 'Login failed: $e';
      notifyListeners();
      return _errorMessage;
    }
  }

  Future<String?> _registerWithEmail({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    _errorMessage = null;
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final trimmedName = name.trim();
      if (trimmedName.isNotEmpty) {
        await cred.user?.updateDisplayName(trimmedName);
        await cred.user?.reload();
      }
      final user = _auth.currentUser ?? cred.user;
      if (user != null) {
        await _saveUserRole(
          uid: user.uid,
          name: trimmedName,
          email: email.trim(),
          role: role,
        );
      }

      _isOwner = role == roleOwner;
      notifyListeners();
      return null;
    } on FirebaseAuthException catch (e) {
      final msg = switch (e.code) {
        'email-already-in-use' => 'An account with this email already exists.',
        'weak-password' => 'Password is too weak (minimum 6 characters).',
        'invalid-email' => 'Invalid email address.',
        _ => e.message ?? 'Registration failed.',
      };
      _errorMessage = msg;
      notifyListeners();
      return msg;
    } catch (e) {
      _errorMessage = 'Registration failed: $e';
      notifyListeners();
      return _errorMessage;
    }
  }

  Future<bool> _signInWithGoogleForRole(String expectedRole) async {
    _errorMessage = null;
    try {
      final credential = await _performGoogleSignIn();
      if (credential == null) return false; // User cancelled

      final user = credential.user;
      if (user == null) {
        _errorMessage = 'Google Sign-In failed.';
        notifyListeners();
        return false;
      }

      final roleError = await _verifyAndSyncRole(user, expectedRole);
      if (roleError != null) {
        _errorMessage = roleError;
        notifyListeners();
        return false;
      }

      _isOwner = expectedRole == roleOwner;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = e.message ?? 'Google Sign-In failed.';
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Google Sign-In failed: $e';
      notifyListeners();
      return false;
    }
  }

  /// Checks `users/{uid}` in Firestore to enforce customer vs. owner separation.
  /// Returns an error message on mismatch, or null if valid.
  Future<String?> _verifyAndSyncRole(User user, String expectedRole) async {
    try {
      final docRef = _firestore.collection('users').doc(user.uid);
      final doc = await docRef.get();
      if (doc.exists) {
        final storedRole = doc.data()?['role'] as String?;
        if (storedRole != null &&
            storedRole.isNotEmpty &&
            storedRole != expectedRole) {
          await _signOutSilently();
          return expectedRole == roleOwner
              ? 'This account is registered as a Customer. Please use Customer Login.'
              : 'This account is registered as a Store Owner. Please use the Owner Portal.';
        }
      }

      if (!doc.exists || (doc.data()?['role'] as String?)?.isEmpty != false) {
        await _saveUserRole(
          uid: user.uid,
          name: user.displayName ?? '',
          email: user.email ?? '',
          role: expectedRole,
        );
      }
      return null;
    } catch (e) {
      debugPrint('Role verification skipped/error: $e');
      return null;
    }
  }

  Future<void> _saveUserRole({
    required String uid,
    required String name,
    required String email,
    required String role,
  }) async {
    try {
      await _firestore.collection('users').doc(uid).set({
        'uid': uid,
        'name': name,
        'email': email,
        'role': role,
        'updatedAt': DateTime.now().toIso8601String(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Failed to save user role to Firestore: $e');
    }
  }

  /// Sends password reset email via Firebase Auth. Returns null on success.
  Future<String?> sendPasswordResetEmail(String email) async {
    if (email.trim().isEmpty) {
      return 'Please enter your email address.';
    }
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Could not send reset email.';
    } catch (e) {
      return 'Could not send reset email: $e';
    }
  }

  Future<UserCredential?> _performGoogleSignIn() async {
    // Clear any cached Google session so the account picker is always shown.
    try {
      await _googleSignIn.signOut();
    } catch (_) {}

    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) return null;

    final googleAuth = await googleUser.authentication;
    final oauthCredential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
    return _auth.signInWithCredential(oauthCredential);
  }

  Future<void> _signOutSilently() async {
    _isOwner = false;
    try {
      await _googleSignIn.signOut();
    } catch (_) {}
    await _auth.signOut();
  }

  Future<void> logout() async {
    _errorMessage = null;
    await _signOutSilently();
    notifyListeners();
  }
}
