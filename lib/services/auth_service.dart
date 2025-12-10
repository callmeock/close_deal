import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'app_preferences.dart';

/// Auth Service (Story 9.1, 9.2)
/// 
/// Manages authentication and guest mode
/// Guest mode state in AuthService (Story 9.1)
/// No authentication required for core features (Story 9.1)
class AuthService with ChangeNotifier {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
  );
  
  // Lazy initialization - Firebase may not be initialized when AuthService is created
  FirebaseAuth? _auth;
  FirebaseAuth get auth {
    _auth ??= FirebaseAuth.instance;
    return _auth!;
  }

  User? _user;
  bool _isLoading = false;
  bool _initialized = false;

  User? get user => _user;
  bool get isAuthenticated => _user != null;
  // Guest mode: Allows full app usage without account (FR1) - Story 9.1
  bool get isGuestMode => _user == null;
  bool get isLoading => _isLoading;

  /// Auth Service (Story 9.1, 9.2)
  /// 
  /// Manages authentication and guest mode
  /// Guest mode state in AuthService (Story 9.1)
  /// No authentication required for core features (Story 9.1)
  /// Session management in AuthService (Story 9.3)
  /// Use Firebase Auth session persistence (Story 9.3)
  /// Check auth state on app startup (Story 9.3)
  /// Handle token refresh automatically (Story 9.3)
  AuthService._internal() {
    // Don't initialize Firebase here - wait until Firebase is initialized
  }

  /// Initialize auth service after Firebase is initialized
  Future<void> initialize() async {
    if (_initialized) return;
    
    try {
      // Restores user session on app launch (Story 9.3)
      // Maintains session across app restarts (FR3) - Story 9.3
      // Firebase Auth automatically persists session token
      auth.authStateChanges().listen((User? user) {
        _user = user;
        notifyListeners();
      });
      
      // Check auth state on app startup (Story 9.3)
      // Restores user session on app launch (Story 9.3)
      await _initializeSession();
      _initialized = true;
    } catch (e) {
      debugPrint('AuthService initialization hatası: $e');
      // Continue without Firebase if initialization fails
      _initialized = true;
    }
  }

  /// Initialize session on app startup (Story 9.3)
  /// 
  /// Restores user session on app launch (Story 9.3)
  /// Maintains session across app restarts (FR3) - Story 9.3
  Future<void> _initializeSession() async {
    try {
      // Firebase Auth automatically restores session on app startup
      _user = auth.currentUser;
      
      // Update user info if session exists
      if (_user != null) {
        await AppPreferences().setUserName(_user!.displayName ?? 'Kullanıcı');
        await AppPreferences().setUserEmail(_user!.email ?? '');
      }
      
      notifyListeners();
    } catch (e) {
      debugPrint('Session initialization hatası: $e');
      // Handle session expiration gracefully (Story 9.3)
      _user = null;
      notifyListeners();
    }
  }

  /// Sign in with Google (Story 9.2)
  /// 
  /// Handles Google Sign-In authentication (Story 9.2)
  /// Creates user account in Firebase Auth (Story 9.2)
  /// Stores user session securely (Story 9.2)
  Future<User?> signInWithGoogle() async {
    try {
      setLoading(true);

      // Google Sign-In
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        // Kullanıcı iptal etti
        setLoading(false);
        return null;
      }

      // Google Authentication
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // Firebase ile credential oluştur
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Firebase'e sign in
      // Creates user account in Firebase Auth (Story 9.2)
      final UserCredential userCredential =
          await auth.signInWithCredential(credential);
      _user = userCredential.user;

      // Kullanıcı bilgilerini kaydet
      // Stores user session securely (Story 9.2)
      if (_user != null) {
        await AppPreferences().setUserName(_user!.displayName ?? 'Kullanıcı');
        await AppPreferences().setUserEmail(_user!.email ?? '');
      }

      setLoading(false);
      return _user;
    } catch (e) {
      debugPrint('Google Sign-In hatası: $e');
      setLoading(false);
      rethrow;
    }
  }

  /// Register with email and password (Story 9.2)
  /// 
  /// Handles email/password registration (Story 9.2)
  /// Creates user account in Firebase Auth (Story 9.2)
  /// Stores user session securely (Story 9.2)
  Future<User?> registerWithEmailAndPassword(String email, String password, String displayName) async {
    try {
      setLoading(true);

      // Creates user account in Firebase Auth (Story 9.2)
      final UserCredential userCredential = await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      _user = userCredential.user;

      // Update display name
      if (_user != null) {
        await _user!.updateDisplayName(displayName);
        await _user!.reload();
        _user = auth.currentUser;
      }

      // Stores user session securely (Story 9.2)
      if (_user != null) {
        await AppPreferences().setUserName(displayName);
        await AppPreferences().setUserEmail(email);
      }

      setLoading(false);
      return _user;
    } catch (e) {
      debugPrint('Email registration hatası: $e');
      setLoading(false);
      rethrow;
    }
  }

  /// Sign in with email and password (Story 9.3)
  /// 
  /// Authenticates user credentials (FR3) - Story 9.3
  /// Maintains session across app restarts (FR3) - Story 9.3
  /// Stores session token securely (Story 9.3)
  Future<User?> signInWithEmailAndPassword(String email, String password) async {
    try {
      setLoading(true);

      // Authenticates user credentials (FR3) - Story 9.3
      final UserCredential userCredential = await auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      _user = userCredential.user;

      // Stores user session securely (Story 9.3)
      // Firebase Auth automatically persists session token
      if (_user != null) {
        await AppPreferences().setUserName(_user!.displayName ?? 'Kullanıcı');
        await AppPreferences().setUserEmail(_user!.email ?? '');
      }

      setLoading(false);
      return _user;
    } catch (e) {
      debugPrint('Email sign-in hatası: $e');
      setLoading(false);
      rethrow;
    }
  }

  /// Sign out (Story 9.4)
  /// 
  /// Logs out user from account (FR4) - Story 9.4
  /// Clears session tokens (Story 9.4)
  /// Returns to guest mode (Story 9.4)
  /// Preserves local preferences (selected brands, favorites) (Story 9.4)
  Future<void> signOut() async {
    try {
      setLoading(true);
      
      // Logs out user from account (FR4) - Story 9.4
      // Clears session tokens (Story 9.4)
      await _googleSignIn.signOut();
      await auth.signOut();
      _user = null;
      
      // Clear user info from AppPreferences
      // Note: Local preferences (selected brands, favorites) are preserved (Story 9.4)
      await AppPreferences().setUserName('');
      await AppPreferences().setUserEmail('');
      
      // Returns to guest mode (Story 9.4)
      setLoading(false);
    } catch (e) {
      debugPrint('Sign out hatası: $e');
      setLoading(false);
      rethrow;
    }
  }

  /// Get current user (Story 9.3)
  /// 
  /// Restores user session on app launch (Story 9.3)
  /// Maintains session across app restarts (FR3) - Story 9.3
  Future<User?> getCurrentUser() async {
    try {
      _user = auth.currentUser;
      
      // Handle session expiration gracefully (Story 9.3)
      if (_user != null) {
        // Refresh token if needed (Firebase Auth handles automatically)
        await _user!.reload();
        _user = auth.currentUser;
      }
      
      return _user;
    } catch (e) {
      debugPrint('Get current user hatası: $e');
      // Handle session expiration gracefully (Story 9.3)
      _user = null;
      return null;
    }
  }

  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}

