// lib/providers/auth_provider.dart
import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';

enum AuthState { initial, loading, authenticated, unauthenticated, error }

enum AuthErrorType {
  wrongCredentials,
  emailAlreadyUsed,
  emailNotVerified,
  serverUnreachable,
  tooManyRequests,
  unknown
}

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  AuthProvider(this._authService);

  AuthState _state = AuthState.initial;
  User? _user;
  AuthErrorType? _errorType;

  AuthState get state => _state;
  User? get user => _user;
  AuthErrorType? get errorType => _errorType;

  /// Email du compte qui attend sa confirmation (null sinon).
  String? _emailAConfirmer;
  String? get emailAConfirmer => _emailAConfirmer;
  void effacerEmailAConfirmer() => _emailAConfirmer = null;

  Future<void> checkAuth() async {
    _setState(AuthState.loading);
    try {
      _user = await _authService.me();
      _setState(AuthState.authenticated);
    } catch (_) {
      await _authService.deconnexion();
      _setState(AuthState.unauthenticated);
    }
  }

  Future<void> handleTokenExpire() async {
    await _authService.deconnexion();
    _user = null;
    _setState(AuthState.unauthenticated);
  }

  Future<bool> connexion(String email, String password) async {
    _setState(AuthState.loading);
    try {
      _user = await _authService.connexion(email, password);
      _setState(AuthState.authenticated);
      return true;
    } on ApiException catch (e) {
      if (e.code == 'email_non_verifie') {
        _errorType = AuthErrorType.emailNotVerified;
        _emailAConfirmer = email;
      } else {
        _errorType = _mapConnexionError(e.statusCode);
      }
      _setState(AuthState.error);
      return false;
    } catch (_) {
      _errorType = AuthErrorType.serverUnreachable;
      _setState(AuthState.error);
      return false;
    }
  }

  /// Inscription : le compte est créé mais reste à activer par email.
  /// L'API n'ouvre pas de session ; on expose l'email à confirmer.
  Future<bool> inscription(String email, String password) async {
    _setState(AuthState.loading);
    try {
      await _authService.inscription(email, password);
      _emailAConfirmer = email;
      _setState(AuthState.unauthenticated);
      return true;
    } on ApiException catch (e) {
      _errorType = _mapInscriptionError(e.statusCode);
      _setState(AuthState.error);
      return false;
    } catch (_) {
      _errorType = AuthErrorType.serverUnreachable;
      _setState(AuthState.error);
      return false;
    }
  }

  /// Renvoie le lien d'activation. Vrai si la requête est bien partie.
  Future<bool> renvoyerVerification(String email) async {
    try {
      await _authService.renvoyerVerification(email);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Demande un lien de réinitialisation. Vrai si la requête est bien partie.
  Future<bool> motDePasseOublie(String email) async {
    try {
      await _authService.motDePasseOublie(email);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> deconnexion() async {
    await _authService.deconnexion();
    _user = null;
    _setState(AuthState.unauthenticated);
  }

  AuthErrorType _mapConnexionError(int statusCode) {
    if (statusCode == 0) return AuthErrorType.serverUnreachable;
    if (statusCode == 400 || statusCode == 401) return AuthErrorType.wrongCredentials;
    if (statusCode == 429) return AuthErrorType.tooManyRequests;
    return AuthErrorType.unknown;
  }

  AuthErrorType _mapInscriptionError(int statusCode) {
    if (statusCode == 0) return AuthErrorType.serverUnreachable;
    if (statusCode == 400) return AuthErrorType.emailAlreadyUsed;
    if (statusCode == 429) return AuthErrorType.tooManyRequests;
    return AuthErrorType.unknown;
  }

  void _setState(AuthState s) {
    _state = s;
    notifyListeners();
  }
}
