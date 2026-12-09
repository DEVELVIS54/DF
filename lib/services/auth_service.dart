// lib/services/auth_service.dart
import '../models/user.dart';
import 'api_service.dart';
import 'storage_service.dart';

class AuthService {
  final ApiService _api;
  final StorageService _storage;

  AuthService(this._api, this._storage);

  /// Crée le compte. L'API n'ouvre pas de session : elle envoie un lien
  /// d'activation par email. Il faut confirmer avant de se connecter.
  Future<void> inscription(String email, String password) async {
    try {
      final String username = email.split('@')[0];
      await _api.post(
        '/auth/inscription/',
        {'email': email, 'password': password, 'username': username},
        auth: false,
      );
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException(0, 'Serveur inaccessible');
    }
  }

  Future<void> renvoyerVerification(String email) =>
      _postSansAuth('/auth/renvoyer-verification/', email);

  Future<void> motDePasseOublie(String email) =>
      _postSansAuth('/auth/mot-de-passe-oublie/', email);

  Future<void> _postSansAuth(String path, String email) async {
    try {
      await _api.post(path, {'email': email}, auth: false);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException(0, 'Serveur inaccessible');
    }
  }

  Future<User> connexion(String email, String password) async {
    try {
      final data = await _api.post(
        '/auth/connexion/',
        {'email': email, 'password': password},
        auth: false,
      );
      await _storage.saveTokens(
        data['access'] as String,
        data['refresh'] as String,
      );
      try {
        return await me();
      } catch (_) {
        return User(id: 0, email: email);
      }
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException(0, 'Serveur inaccessible');
    }
  }

  Future<User> me() async {
    final data = await _api.get('/auth/me/');
    return User.fromJson(data);
  }

  Future<void> deconnexion() => _storage.clearTokens();
}