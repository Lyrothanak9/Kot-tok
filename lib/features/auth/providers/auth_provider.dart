import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  bool _isLoading = false;
  bool _isDisposed = false;
  bool _requiresEmailConfirmation = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  bool get requiresEmailConfirmation => _requiresEmailConfirmation;
  String? get errorMessage => _errorMessage;

  void _notify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  void clearError() {
    _errorMessage = null;
    _notify();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    _requiresEmailConfirmation = false;
    _notify();

    try {
      await _authService.signIn(email: email, password: password);
      _isLoading = false;
      _notify();
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      _isLoading = false;
      _notify();
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      _notify();
      return false;
    }
  }

  Future<bool> signUp(String email, String password, {String? username}) async {
    _isLoading = true;
    _errorMessage = null;
    _requiresEmailConfirmation = false;
    _notify();

    try {
      final response = await _authService.signUp(
        email: email,
        password: password,
        username: username,
      );
      _requiresEmailConfirmation = response.session == null;
      _isLoading = false;
      _notify();
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      _isLoading = false;
      _notify();
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      _notify();
      return false;
    }
  }

  Future<bool> resetPassword(String email) async {
    _isLoading = true;
    _errorMessage = null;
    _notify();

    try {
      await _authService.resetPassword(email: email);
      _isLoading = false;
      _notify();
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      _isLoading = false;
      _notify();
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      _notify();
      return false;
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _notify();
  }
}
