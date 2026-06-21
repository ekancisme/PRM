import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../repositories/auth_repository.dart';
import '../repositories/database_repository.dart';

enum AuthStatus {
  uninitialized,
  authenticating,
  authenticated,
  unauthenticated,
  error
}

class AuthProvider with ChangeNotifier {
  final AuthRepository _authRepository = getAuthRepository();
  final DatabaseRepository _dbRepository = databaseRepositoryInstance;

  AuthStatus _status = AuthStatus.uninitialized;
  UserModel? _userModel;
  String? _errorMessage;

  AuthProvider() {
    _authRepository.onAuthStateChanged.listen(_onAuthStateChanged);
  }

  AuthStatus get status => _status;
  UserModel? get userModel => _userModel;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == AuthStatus.authenticating;

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> _onAuthStateChanged(UserModel? user) async {
    if (user == null) {
      _status = AuthStatus.unauthenticated;
      _userModel = null;
    } else {
      try {
        _userModel = await _dbRepository.getUserProfile(user.uid);
        _status = AuthStatus.authenticated;
      } catch (e) {
        _userModel = user;
        _status = AuthStatus.authenticated;
      }
    }
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _status = AuthStatus.authenticating;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _authRepository.loginWithEmail(email, password);
      if (user != null) {
        _userModel = await _dbRepository.getUserProfile(user.uid);
        _status = AuthStatus.authenticated;
        notifyListeners();
        return true;
      } else {
        _status = AuthStatus.unauthenticated;
        _errorMessage = "Authentication failed.";
        notifyListeners();
        return false;
      }
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.toString().replaceFirst("Exception: ", "");
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String email, String password, String name, String phone) async {
    _status = AuthStatus.authenticating;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _authRepository.registerWithEmail(email, password, name, phone);
      if (user != null) {
        // Save profile
        await _dbRepository.updateUserProfile(user);
        _userModel = user;
        _status = AuthStatus.authenticated;
        notifyListeners();
        return true;
      } else {
        _status = AuthStatus.unauthenticated;
        _errorMessage = "Registration failed.";
        notifyListeners();
        return false;
      }
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.toString().replaceFirst("Exception: ", "");
      notifyListeners();
      return false;
    }
  }

  Future<bool> loginWithGoogle() async {
    _status = AuthStatus.authenticating;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _authRepository.signInWithGoogle();
      if (user != null) {
        // Ensure profile exists
        try {
          _userModel = await _dbRepository.getUserProfile(user.uid);
        } catch (_) {
          await _dbRepository.updateUserProfile(user);
          _userModel = user;
        }
        _status = AuthStatus.authenticated;
        notifyListeners();
        return true;
      }
      _status = AuthStatus.unauthenticated;
      return false;
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.toString().replaceFirst("Exception: ", "");
      notifyListeners();
      return false;
    }
  }

  Future<bool> sendPasswordReset(String email) async {
    try {
      await _authRepository.sendPasswordResetEmail(email);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst("Exception: ", "");
      notifyListeners();
      return false;
    }
  }

  Future<void> updateProfile({required String name, required String phone}) async {
    if (_userModel == null) return;
    final updated = _userModel!.copyWith(name: name, phone: phone);
    await _dbRepository.updateUserProfile(updated);
    _userModel = updated;
    notifyListeners();
  }

  Future<void> renewSubscription(String tier, int days) async {
    if (_userModel == null) return;
    final updated = _userModel!.copyWith(
      memberTier: tier,
      expiryDate: DateTime.now().add(Duration(days: days)),
    );
    await _dbRepository.updateUserProfile(updated);
    _userModel = updated;
    notifyListeners();
  }

  Future<void> logout() async {
    await _authRepository.logout();
    _status = AuthStatus.unauthenticated;
    _userModel = null;
    notifyListeners();
  }
}
