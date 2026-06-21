import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:cloud_firestore/cloud_firestore.dart' as fs;
import '../models/user_model.dart';
import '../core/mock_data.dart';
import '../core/config.dart';

abstract class AuthRepository {
  Future<UserModel?> loginWithEmail(String email, String password);
  Future<UserModel?> registerWithEmail(String email, String password, String name, String phone);
  Future<UserModel?> signInWithGoogle();
  Future<void> sendPasswordResetEmail(String email);
  Future<void> logout();
  Stream<UserModel?> get onAuthStateChanged;
  UserModel? get currentUser;
}

class MockAuthRepository implements AuthRepository {
  final StreamController<UserModel?> _authStateController = StreamController<UserModel?>.broadcast();
  UserModel? _currentUser;
  
  // Seed registered users in-memory for Mock Mode
  final Map<String, Map<String, String>> _registeredUsers = {
    'john.doe@gymmate.com': {'password': 'password123', 'name': 'John Doe', 'phone': '+1 (555) 000-1234'},
  };

  MockAuthRepository() {
    // Pre-populate with default user
    _currentUser = null;
    _authStateController.add(null);
  }

  @override
  UserModel? get currentUser => _currentUser;

  @override
  Stream<UserModel?> get onAuthStateChanged => _authStateController.stream;

  @override
  Future<UserModel?> loginWithEmail(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 1000));
    final normalizedEmail = email.trim().toLowerCase();
    
    if (_registeredUsers.containsKey(normalizedEmail)) {
      if (_registeredUsers[normalizedEmail]!['password'] == password) {
        _currentUser = UserModel(
          uid: "mock_user_${normalizedEmail.hashCode}",
          name: _registeredUsers[normalizedEmail]!['name']!,
          email: normalizedEmail,
          phone: _registeredUsers[normalizedEmail]!['phone']!,
          memberTier: "Gold Member",
          joinDate: DateTime(2024, 1, 12),
          expiryDate: DateTime.now().add(const Duration(days: 24)),
        );
        _authStateController.add(_currentUser);
        return _currentUser;
      } else {
        throw Exception("Incorrect password.");
      }
    } else {
      // Allow any login for mock testing if password is 'password' or 'password123'
      if (password == 'password' || password == 'password123') {
        _currentUser = UserModel(
          uid: "mock_user_${normalizedEmail.hashCode}",
          name: normalizedEmail.split('@')[0].toUpperCase(),
          email: normalizedEmail,
          phone: "+1 (555) 123-4567",
          memberTier: "Gold Member",
          joinDate: DateTime.now().subtract(const Duration(days: 10)),
          expiryDate: DateTime.now().add(const Duration(days: 20)),
        );
        _registeredUsers[normalizedEmail] = {
          'password': password,
          'name': _currentUser!.name,
          'phone': _currentUser!.phone
        };
        _authStateController.add(_currentUser);
        return _currentUser;
      }
      throw Exception("User not found. Use password123 to register automatically.");
    }
  }

  @override
  Future<UserModel?> registerWithEmail(String email, String password, String name, String phone) async {
    await Future.delayed(const Duration(milliseconds: 1200));
    final normalizedEmail = email.trim().toLowerCase();
    
    if (_registeredUsers.containsKey(normalizedEmail)) {
      throw Exception("Email address is already in use.");
    }

    _registeredUsers[normalizedEmail] = {
      'password': password,
      'name': name,
      'phone': phone,
    };

    _currentUser = UserModel(
      uid: "mock_user_${normalizedEmail.hashCode}",
      name: name,
      email: normalizedEmail,
      phone: phone,
      memberTier: "Starter Core",
      joinDate: DateTime.now(),
      expiryDate: DateTime.now().add(const Duration(days: 30)),
    );
    
    _authStateController.add(_currentUser);
    return _currentUser;
  }

  @override
  Future<UserModel?> signInWithGoogle() async {
    await Future.delayed(const Duration(milliseconds: 800));
    _currentUser = UserModel(
      uid: "mock_google_user",
      name: "Google Gymmate",
      email: "google.user@gymmate.com",
      phone: "+1 (555) 999-9999",
      memberTier: "Gold Member",
      joinDate: DateTime.now(),
      expiryDate: DateTime.now().add(const Duration(days: 24)),
    );
    _authStateController.add(_currentUser);
    return _currentUser;
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    await Future.delayed(const Duration(milliseconds: 800));
    final normalizedEmail = email.trim().toLowerCase();
    if (!normalizedEmail.contains('@') || !normalizedEmail.contains('.')) {
      throw Exception("Invalid email address.");
    }
    // Completed successfully in mock
  }

  @override
  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _currentUser = null;
    _authStateController.add(null);
  }
}

class FirebaseAuthRepository implements AuthRepository {
  final fb.FirebaseAuth _auth = fb.FirebaseAuth.instance;
  final fs.FirebaseFirestore _firestore = fs.FirebaseFirestore.instance;

  @override
  UserModel? get currentUser {
    final fb.User? firebaseUser = _auth.currentUser;
    if (firebaseUser == null) return null;
    // We cannot block synchronously to fetch from firestore,
    // so we return a placeholder model and let the stream handle the actual user updates.
    return UserModel(
      uid: firebaseUser.uid,
      name: firebaseUser.displayName ?? '',
      email: firebaseUser.email ?? '',
      phone: firebaseUser.phoneNumber ?? '',
      memberTier: 'Regular Member',
      joinDate: DateTime.now(),
      expiryDate: DateTime.now(),
    );
  }

  @override
  Stream<UserModel?> get onAuthStateChanged {
    return _auth.authStateChanges().asyncMap((firebaseUser) async {
      if (firebaseUser == null) return null;
      try {
        final doc = await _firestore.collection('users').doc(firebaseUser.uid).get();
        if (doc.exists && doc.data() != null) {
          return UserModel.fromMap(doc.data()!, firebaseUser.uid);
        }
      } catch (e) {
        // Return fallback if firestore fails
      }
      return UserModel(
        uid: firebaseUser.uid,
        name: firebaseUser.displayName ?? '',
        email: firebaseUser.email ?? '',
        phone: firebaseUser.phoneNumber ?? '',
        memberTier: 'Regular Member',
        joinDate: DateTime.now(),
        expiryDate: DateTime.now(),
      );
    });
  }

  @override
  Future<UserModel?> loginWithEmail(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    if (credential.user == null) return null;
    final doc = await _firestore.collection('users').doc(credential.user!.uid).get();
    if (doc.exists && doc.data() != null) {
      return UserModel.fromMap(doc.data()!, credential.user!.uid);
    }
    return UserModel(
      uid: credential.user!.uid,
      name: credential.user!.displayName ?? '',
      email: credential.user!.email ?? '',
      phone: credential.user!.phoneNumber ?? '',
      memberTier: 'Regular Member',
      joinDate: DateTime.now(),
      expiryDate: DateTime.now(),
    );
  }

  @override
  Future<UserModel?> registerWithEmail(String email, String password, String name, String phone) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    if (credential.user == null) return null;
    
    await credential.user!.updateDisplayName(name);
    
    final newUser = UserModel(
      uid: credential.user!.uid,
      name: name,
      email: email.trim(),
      phone: phone,
      memberTier: 'Starter Core',
      joinDate: DateTime.now(),
      expiryDate: DateTime.now().add(const Duration(days: 30)),
    );

    await _firestore.collection('users').doc(credential.user!.uid).set(newUser.toMap());
    return newUser;
  }

  @override
  Future<UserModel?> signInWithGoogle() async {
    // Standard mock placeholder. Production code should integrate google_sign_in package.
    throw UnimplementedError("Google Sign-In needs google_sign_in package dependency.");
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  @override
  Future<void> logout() async {
    await _auth.signOut();
  }
}

/// Factory to get active repository
AuthRepository getAuthRepository() {
  if (AppConfig.useFirebaseBackend) {
    return FirebaseAuthRepository();
  } else {
    return MockAuthRepository();
  }
}
