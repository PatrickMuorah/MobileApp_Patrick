import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({required AuthService authService}) : _authService = authService {
    _subscription = _authService.authStateChanges.listen(_onAuthChanged);
  }

  final AuthService _authService;
  late final StreamSubscription<User?> _subscription;
  User? _user;
  bool _isInitialized = false;
  bool _isLoading = false;
  String? _errorMessage;
  User? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get isInitialized => _isInitialized;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void _onAuthChanged(User? user) {
    _user = user;
    _isInitialized = true;
    notifyListeners();
  }

  Future<bool> signIn({required String email, required String password}) =>
      _run(() => _authService.signIn(email: email, password: password));

  Future<bool> register({required String email, required String password}) =>
      _run(() => _authService.register(email: email, password: password));

  Future<bool> sendPasswordReset({required String email}) =>
      _run(() => _authService.sendPasswordResetEmail(email: email));

  Future<bool> signOut() => _run(() => _authService.signOut());

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> _run(Future<void> Function() action) async {
    if (_isLoading) return false;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await action();
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Something went wrong... Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}