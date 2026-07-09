import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/env_config.dart';
import 'token_store.dart';

/// Result of an admin login attempt.
class AdminLoginResult {
  final bool success;
  final String? message;
  final String? name;
  final String? email;

  AdminLoginResult({
    required this.success,
    this.message,
    this.name,
    this.email,
  });
}

/// Handles admin authentication against the backend.
class AuthApiService {
  static final AuthApiService _instance = AuthApiService._internal();
  factory AuthApiService() => _instance;
  AuthApiService._internal();

  /// POST /api/auth/admin/login
  Future<AdminLoginResult> login(String email, String password) async {
    try {
      final response = await http
          .post(
            Uri.parse('${EnvConfig.apiBaseUrl}/auth/admin/login'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({'email': email.trim(), 'password': password}),
          )
          .timeout(
            Duration(seconds: EnvConfig.apiTimeout),
            onTimeout: () => throw Exception('Request timeout'),
          );

      final jsonData = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200 &&
          jsonData['success'] == true &&
          jsonData['token'] != null) {
        TokenStore.setToken(jsonData['token'] as String);
        final user = jsonData['user'] as Map<String, dynamic>?;
        return AdminLoginResult(
          success: true,
          name: user?['name'] as String?,
          email: user?['email'] as String?,
        );
      }

      return AdminLoginResult(
        success: false,
        message: (jsonData['message'] as String?) ?? 'Invalid credentials',
      );
    } catch (e) {
      return AdminLoginResult(
        success: false,
        message: 'Login failed. Please check your connection and try again.',
      );
    }
  }
}
