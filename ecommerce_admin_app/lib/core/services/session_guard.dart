import 'package:flutter/material.dart';
import 'token_store.dart';

/// Central handler for expired/invalid admin sessions.
///
/// When the backend rejects a request with 401, the stored token is stale
/// (expired or revoked), so it is cleared and the user is redirected to the
/// login screen to obtain a fresh one.
class SessionGuard {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  /// Call with the response status code of any authenticated API request.
  /// On 401: clears the persisted session and redirects to /login.
  static void handleUnauthorized(int statusCode) {
    if (statusCode != 401) return;
    TokenStore.clear();
    final navigator = navigatorKey.currentState;
    if (navigator != null) {
      navigator.pushNamedAndRemoveUntil('/login', (route) => false);
    }
  }

  /// Route guard: if no session exists, redirect to /login after this frame.
  /// Returns true when a redirect was scheduled.
  static bool requireAuth(BuildContext context) {
    if (TokenStore.isAuthenticated) return false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final navigator = navigatorKey.currentState;
      if (navigator != null) {
        navigator.pushNamedAndRemoveUntil('/login', (route) => false);
      }
    });
    return true;
  }
}
