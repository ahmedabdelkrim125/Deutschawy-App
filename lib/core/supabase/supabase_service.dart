import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_config.dart';

class SupabaseService {
  SupabaseService._();

  static final SupabaseService instance = SupabaseService._();

  bool _initialized = false;

  bool get isInitialized => _initialized;

  SupabaseClient? get client =>
      _initialized ? Supabase.instance.client : null;

  Session? get currentSession => client?.auth.currentSession;

  User? get currentUser => client?.auth.currentUser;

  String? get currentUserId => currentUser?.id;

  String? get currentAccessToken => currentSession?.accessToken;

  bool get isAuthenticated => currentSession != null && currentUser != null;

  Stream<AuthState>? get onAuthStateChange => client?.auth.onAuthStateChange;

  /// Returns a SharedPreferences key scoped to the currently authenticated user
  /// so cached records are isolated across accounts.
  String scopedStorageKey(String baseKey) {
    final userId = currentUserId;
    if (userId == null || userId.isEmpty) return baseKey;
    return '${baseKey}_$userId';
  }

  Future<void> initialize() async {
    if (_initialized) return;
    try {
      await Supabase.initialize(
        url: SupabaseConfig.url,
        publishableKey: SupabaseConfig.publishableKey,
        authOptions: const FlutterAuthClientOptions(
          authFlowType: AuthFlowType.pkce,
        ),
      );
      _initialized = true;
    } catch (error) {
      debugPrint('Supabase initialization warning: $error');
      _initialized = false;
    }
  }

  /// Ensures any existing session is fresh and still valid.
  /// Returns `true` when an authenticated user session is ready.
  Future<bool> hasActiveSession() async {
    final auth = client?.auth;
    if (auth == null) return false;
    var session = auth.currentSession;
    if (session == null) return false;

    if (session.isExpired) {
      try {
        final refreshed = await auth.refreshSession();
        session = refreshed.session;
      } on AuthException {
        await auth.signOut(scope: SignOutScope.local);
        return false;
      } catch (_) {
        // Offline with existing refresh token: allow local cached session.
        return auth.currentUser != null;
      }
    }

    if (session == null) return false;

    try {
      final userResponse = await auth.getUser().timeout(
        const Duration(seconds: 6),
      );
      return userResponse.user != null;
    } on AuthException catch (error) {
      // Token revoked, user deleted, or invalid JWT -> force local sign-out.
      if (error.statusCode == '401' || error.statusCode == '403') {
        await auth.signOut(scope: SignOutScope.local);
        return false;
      }
      return auth.currentUser != null;
    } catch (_) {
      // Network timeout / offline -> keep offline session if present.
      return auth.currentUser != null;
    }
  }
}
