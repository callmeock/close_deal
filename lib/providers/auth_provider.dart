import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();

  User? get user => _authService.user;
  bool get isAuthenticated => _authService.isAuthenticated;
  bool get isLoading => _authService.isLoading;

  /// Sign in with Google (Story 9.2)
  /// 
  /// Handles Google Sign-In authentication (Story 9.2)
  /// Creates user account in Firebase Auth (Story 9.2)
  Future<User?> signInWithGoogle() async {
    try {
      return await _authService.signInWithGoogle();
    } catch (e) {
      debugPrint('Auth Provider Sign-In hatası: $e');
      rethrow;
    }
  }

  /// Register with email and password (Story 9.2)
  /// 
  /// Provides account creation with email (FR2) - Story 9.2
  /// Handles email/password registration (Story 9.2)
  /// Creates user account in Firebase Auth (Story 9.2)
  Future<User?> registerWithEmailAndPassword(String email, String password, String displayName) async {
    try {
      return await _authService.registerWithEmailAndPassword(email, password, displayName);
    } catch (e) {
      debugPrint('Auth Provider Registration hatası: $e');
      rethrow;
    }
  }

  /// Sign in with email and password (Story 9.3)
  /// 
  /// Authenticates user credentials (FR3) - Story 9.3
  /// Maintains session across app restarts (FR3) - Story 9.3
  Future<User?> signInWithEmailAndPassword(String email, String password) async {
    try {
      return await _authService.signInWithEmailAndPassword(email, password);
    } catch (e) {
      debugPrint('Auth Provider Sign-In hatası: $e');
      rethrow;
    }
  }

  /// Sign out (Story 9.4)
  /// 
  /// Logs out user from account (FR4) - Story 9.4
  /// Clears session tokens (Story 9.4)
  /// Returns to guest mode (Story 9.4)
  Future<void> signOut() async {
    try {
      await _authService.signOut();
    } catch (e) {
      debugPrint('Auth Provider Sign-Out hatası: $e');
      rethrow;
    }
  }

  Future<void> checkAuthStatus() async {
    await _authService.getCurrentUser();
  }
}

