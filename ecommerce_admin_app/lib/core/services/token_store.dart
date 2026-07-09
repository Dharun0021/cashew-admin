/// In-memory holder for the admin auth token.
///
/// Kept in memory only (not persisted) so the token cannot be read back out of
/// browser storage by injected scripts. The app starts at the login screen, so
/// the admin authenticates once per session.
class TokenStore {
  static String? _token;

  static String? get token => _token;

  static bool get isAuthenticated => _token != null && _token!.isNotEmpty;

  static void setToken(String token) {
    _token = token;
  }

  static void clear() {
    _token = null;
  }

  /// Standard JSON headers plus Authorization when a token is present.
  static Map<String, String> authHeaders() {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (isAuthenticated) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }
}
