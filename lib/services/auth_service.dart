// lib/services/auth_service.dart
import '../models/user.dart';
import 'api_service.dart';
import 'storage_service.dart';

class AuthService {
  final ApiService _api;
  final StorageService _storage;

  AuthService(this._api, this._storage);

  Future<User> inscription(String email, String password) async {
    final data = await _api.post(
      '/auth/inscription/',
      {'email': email, 'password': password},
      auth: false,
    );
    await _storage.saveTokens(
      data['access'] as String,
      data['refresh'] as String,
    );
    return User.fromJson(data['user'] as Map<String, dynamic>);
  }

  Future<User> connexion(String email, String password) async {
    final data = await _api.post(
      '/auth/connexion/',
      {'email': email, 'password': password},
      auth: false,
    );
    await _storage.saveTokens(
      data['access'] as String,
      data['refresh'] as String,
    );
    // Appel me() optionnel : si ca echoue on retourne un User minimal
    try {
      return await me();
    } catch (_) {
      return User(id: 0, email: email);
    }
  }

  Future<User> me() async {
    final data = await _api.get('/auth/me/');
    return User.fromJson(data);
  }

  Future<void> deconnexion() => _storage.clearTokens();
}