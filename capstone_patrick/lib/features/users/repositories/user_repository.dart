import '../services/auth_service.dart';

class UserRepository {
  final AuthService _authService;
  UserRepository(this._authService);
  
  Future<void> login(String email, String password) {
    return _authService.signIn(email: email, password: password);
  }

  Future<void> register(String email, String password) {
    return _authService.register(email: email, password: password);
  }

  Future<void> logout() {
    return _authService.signOut();
  }
}