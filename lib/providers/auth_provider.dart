import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/socket_service.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  AuthStatus _status = AuthStatus.unknown;
  UserModel? _user;
  String? _errorMessage;

  AuthStatus get status => _status;
  UserModel? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  AuthProvider() {
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    final user = await AuthService.getProfile();
    if (user != null) {
      _user = user;
      _status = AuthStatus.authenticated;
      final token = await AuthService.getToken();
      if (token != null) {
        SocketService.instance.connect(token);
      }
    } else {
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _errorMessage = null;
    final result = await AuthService.login(email, password);
    if (result['success']) {
      _user = result['user'];
      _status = AuthStatus.authenticated;
      final token = await AuthService.getToken();
      if (token != null) SocketService.instance.connect(token);
      notifyListeners();
      return true;
    }
    _errorMessage = result['message'];
    notifyListeners();
    return false;
  }

  Future<bool> register(String username, String email, String password) async {
    _errorMessage = null;
    final result = await AuthService.register(username, email, password);
    if (result['success']) {
      _user = result['user'];
      _status = AuthStatus.authenticated;
      final token = await AuthService.getToken();
      if (token != null) SocketService.instance.connect(token);
      notifyListeners();
      return true;
    }
    _errorMessage = result['message'];
    notifyListeners();
    return false;
  }

  void updateChips(int chips) {
    if (_user != null) {
      _user = _user!.copyWith(chips: chips);
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await AuthService.logout();
    SocketService.instance.disconnect();
    _user = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }
}
