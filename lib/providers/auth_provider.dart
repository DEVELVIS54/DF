// lib/providers/auth_provider.dart
import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';

enum AuthState { initial, loading, authenticated, unauthenticated, error }
enum AuthErrorType { wrongCredentials, serverUnreachable, unknown }

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  AuthProvider(this._authService);

  AuthState _state = AuthState.initial;
  User? _user;
  AuthErrorType? _errorType;

  AuthState get state => _state;
  User? get user => _user;
  AuthErrorType? get errorType => _errorType;

  Future<void> checkAuth() async {
    _setState(AuthState.loading);
    try {
      _user = await _authService.me();
      _setState(AuthState.authenticated);
    } catch (_) {
      _setState(AuthState.unauthenticated);
    }
  }

  Future<bool> connexion(String email, String password) async {
    _setState(AuthState.loading);
    try {
      _user = await _authService.connexion(email, password);
      _setState(AuthState.authenticated);
      return true;
    } on ApiException catch (e) {
      _errorType = (e.statusCode == 400 || e.statusCode == 401)
          ? AuthErrorType.wrongCredentials
          : AuthErrorType.serverUnreachable;
      _setState(AuthState.error);
      return false;
    } catch (_) {
      _errorType = AuthErrorType.serverUnreachable;
      _setState(AuthState.error);
      return false;
    }
  }

  Future<bool> inscription(String email, String password) async {
    _setState(AuthState.loading);
    try {
      _user = await _authService.inscription(email, password);
      _setState(AuthState.authenticated);
      return true;
    } on ApiException catch (e) {
      _errorType = (e.statusCode == 400 || e.statusCode == 401)
          ? AuthErrorType.wrongCredentials
          : AuthErrorType.serverUnreachable;
      _setState(AuthState.error);
      return false;
    } catch (_) {
      _errorType = AuthErrorType.serverUnreachable;
      _setState(AuthState.error);
      return false;
    }
  }

  Future<void> deconnexion() async {
    await _authService.deconnexion();
    _user = null;
    _setState(AuthState.unauthenticated);
  }

  void _setState(AuthState s) {
    _state = s;
    notifyListeners();
  }
}