import 'package:flutter/material.dart';
import '../core/config/env_config.dart';
import '../core/services/api_service.dart';
import '../core/services/auth_api_service.dart';
import '../core/services/token_store.dart';

class AuthProvider extends ChangeNotifier {
  final AuthApiService _authApi = AuthApiService();

  bool _isLoading = false;
  String _adminName = TokenStore.adminName ?? 'Cashew Admin';
  String _adminEmail = TokenStore.adminEmail ?? '';
  String? _errorMessage;

  bool get isAuthenticated => TokenStore.isAuthenticated;
  bool get isLoading => _isLoading;
  String get adminName => _adminName;
  String get adminEmail => _adminEmail;
  String? get errorMessage => _errorMessage;

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _authApi.login(email, password);

    if (result.success) {
      _adminName = result.name ?? 'Cashew Admin';
      _adminEmail = result.email ?? email.trim();
      TokenStore.setProfile(name: _adminName, email: _adminEmail);
    } else {
      _errorMessage = result.message;
    }

    _isLoading = false;
    notifyListeners();
    return result.success;
  }

  void logout() {
    TokenStore.clear();
    _adminName = 'Cashew Admin';
    _adminEmail = '';
    _errorMessage = null;
    notifyListeners();
  }

  /// Updates admin profile via PUT /api/auth/update
  Future<void> updateProfile(String name, String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await ApiService().put<Map<String, dynamic>>(
        '${EnvConfig.apiBaseUrl}/auth/update',
        {'name': name.trim()},
        (json) => json,
      );
      _adminName = name.trim();
      _adminEmail = email.trim();
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
