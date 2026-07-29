import 'package:shared_preferences/shared_preferences.dart';

/// Holder for the admin auth token and profile, persisted via
/// SharedPreferences (localStorage on web) so the session survives page
/// refreshes and hot restarts. The backend JWT itself expires after 7 days.
class TokenStore {
  static const _tokenKey = 'admin_auth_token';
  static const _nameKey = 'admin_name';
  static const _emailKey = 'admin_email';

  static String? _token;
  static String? _adminName;
  static String? _adminEmail;
  static SharedPreferences? _prefs;

  /// Must be awaited once at app startup (before runApp) so the persisted
  /// session is available synchronously everywhere else.
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _token = _prefs!.getString(_tokenKey);
    _adminName = _prefs!.getString(_nameKey);
    _adminEmail = _prefs!.getString(_emailKey);
  }

  static String? get token => _token;

  static String? get adminName => _adminName;

  static String? get adminEmail => _adminEmail;

  static bool get isAuthenticated => _token != null && _token!.isNotEmpty;

  static void setToken(String token) {
    _token = token;
    _prefs?.setString(_tokenKey, token);
  }

  static void setProfile({String? name, String? email}) {
    _adminName = name;
    _adminEmail = email;
    if (name != null) {
      _prefs?.setString(_nameKey, name);
    }
    if (email != null) {
      _prefs?.setString(_emailKey, email);
    }
  }

  static void clear() {
    _token = null;
    _adminName = null;
    _adminEmail = null;
    _prefs?.remove(_tokenKey);
    _prefs?.remove(_nameKey);
    _prefs?.remove(_emailKey);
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
