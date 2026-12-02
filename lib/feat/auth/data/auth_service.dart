import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/localization/app_strings.dart';
import '../../../core/supabase/supabase_config.dart';
import '../../../core/supabase/supabase_service.dart';

enum OtpVerificationMode { signup, recovery, email }

class OtpScreenArgs {
  const OtpScreenArgs({
    required this.email,
    this.fullName = '',
    this.mode = OtpVerificationMode.signup,
  });

  final String email;
  final String fullName;
  final OtpVerificationMode mode;
}

class AuthFailure implements Exception {
  const AuthFailure(this.message, {this.isEmailNotConfirmed = false});

  final String message;
  final bool isEmailNotConfirmed;

  @override
  String toString() => message;
}

class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  SupabaseClient _requireClient(AppStrings strings) {
    final client = SupabaseService.instance.client;
    if (client == null) {
      throw AuthFailure(strings.authGenericError);
    }
    return client;
  }

  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
    required AppStrings strings,
  }) async {
    final client = _requireClient(strings);
    try {
      final res = await client.auth
          .signInWithPassword(email: email.trim(), password: password)
          .timeout(const Duration(seconds: 20));
      if (res.session == null || res.user == null) {
        throw AuthFailure(strings.authGenericError);
      }
      return res;
    } on AuthException catch (error) {
      throw _mapAuthException(error, strings);
    } on TimeoutException {
      throw AuthFailure(strings.networkError);
    } on SocketException {
      throw AuthFailure(strings.networkError);
    } catch (_) {
      throw AuthFailure(strings.authGenericError);
    }
  }

  Future<AuthResponse> signUpWithEmail({
    required String fullName,
    required String email,
    required String password,
    required AppStrings strings,
  }) async {
    final client = _requireClient(strings);
    final trimmedName = fullName.trim();
    final trimmedEmail = email.trim();
    try {
      final res = await client.auth
          .signUp(
            email: trimmedEmail,
            password: password,
            data: {'full_name': trimmedName},
            emailRedirectTo: SupabaseConfig.authRedirectUrl,
          )
          .timeout(const Duration(seconds: 20));

      // Supabase returns a user with empty identities when email confirmation
      // is enabled and an account with this email already exists.
      final identities = res.user?.identities;
      if (res.user != null && identities != null && identities.isEmpty) {
        throw AuthFailure(strings.emailAlreadyInUse);
      }

      if (res.session != null && res.user != null) {
        await _syncProfileName(client, res.user!.id, trimmedName);
      }
      return res;
    } on AuthFailure {
      rethrow;
    } on AuthException catch (error) {
      throw _mapAuthException(error, strings);
    } on TimeoutException {
      throw AuthFailure(strings.networkError);
    } on SocketException {
      throw AuthFailure(strings.networkError);
    } catch (_) {
      throw AuthFailure(strings.authGenericError);
    }
  }

  Future<AuthResponse> verifyOtp({
    required String email,
    required String token,
    required OtpVerificationMode mode,
    required AppStrings strings,
    String fullName = '',
  }) async {
    final client = _requireClient(strings);
    final trimmedToken = token.trim();
    if (trimmedToken.length != 6 || int.tryParse(trimmedToken) == null) {
      throw AuthFailure(strings.otpInvalidOrExpired);
    }

    final otpType = switch (mode) {
      OtpVerificationMode.signup => OtpType.signup,
      OtpVerificationMode.recovery => OtpType.recovery,
      OtpVerificationMode.email => OtpType.email,
    };

    try {
      final res = await client.auth
          .verifyOTP(
            type: otpType,
            email: email.trim(),
            token: trimmedToken,
          )
          .timeout(const Duration(seconds: 20));

      if (res.user != null && fullName.trim().isNotEmpty) {
        await _syncProfileName(client, res.user!.id, fullName.trim());
      }
      return res;
    } on AuthException catch (error) {
      throw _mapAuthException(error, strings, isOtp: true);
    } on TimeoutException {
      throw AuthFailure(strings.networkError);
    } on SocketException {
      throw AuthFailure(strings.networkError);
    } catch (_) {
      throw AuthFailure(strings.authGenericError);
    }
  }

  Future<void> resendOtp({
    required String email,
    required OtpVerificationMode mode,
    required AppStrings strings,
  }) async {
    final client = _requireClient(strings);
    final trimmedEmail = email.trim();
    try {
      switch (mode) {
        case OtpVerificationMode.signup:
          await client.auth
              .resend(
                type: OtpType.signup,
                email: trimmedEmail,
                emailRedirectTo: SupabaseConfig.authRedirectUrl,
              )
              .timeout(const Duration(seconds: 20));
        case OtpVerificationMode.recovery:
          await client.auth
              .resetPasswordForEmail(
                trimmedEmail,
                redirectTo: SupabaseConfig.authRedirectUrl,
              )
              .timeout(const Duration(seconds: 20));
        case OtpVerificationMode.email:
          await client.auth
              .signInWithOtp(
                email: trimmedEmail,
                emailRedirectTo: SupabaseConfig.authRedirectUrl,
              )
              .timeout(const Duration(seconds: 20));
      }
    } on AuthException catch (error) {
      throw _mapAuthException(error, strings);
    } on TimeoutException {
      throw AuthFailure(strings.networkError);
    } on SocketException {
      throw AuthFailure(strings.networkError);
    } catch (_) {
      throw AuthFailure(strings.authGenericError);
    }
  }

  Future<void> sendPasswordResetOtp({
    required String email,
    required AppStrings strings,
  }) async {
    await resendOtp(
      email: email,
      mode: OtpVerificationMode.recovery,
      strings: strings,
    );
  }

  Future<void> verifyRecoveryAndSetPassword({
    required String email,
    required String token,
    required String newPassword,
    required AppStrings strings,
  }) async {
    final client = _requireClient(strings);
    await verifyOtp(
      email: email,
      token: token,
      mode: OtpVerificationMode.recovery,
      strings: strings,
    );
    try {
      await client.auth
          .updateUser(UserAttributes(password: newPassword))
          .timeout(const Duration(seconds: 20));
    } on AuthException catch (error) {
      throw _mapAuthException(error, strings);
    } on TimeoutException {
      throw AuthFailure(strings.networkError);
    } on SocketException {
      throw AuthFailure(strings.networkError);
    } catch (_) {
      throw AuthFailure(strings.authGenericError);
    }
  }

  Future<void> signOut({bool allDevices = false}) async {
    final client = SupabaseService.instance.client;
    if (client == null) return;
    await client.auth.signOut(
      scope: allDevices ? SignOutScope.global : SignOutScope.local,
    );
  }

  Future<void> _syncProfileName(
    SupabaseClient client,
    String userId,
    String fullName,
  ) async {
    if (fullName.isEmpty) return;
    try {
      await client.from('profiles').upsert({
        'id': userId,
        'full_name': fullName,
      });
    } catch (_) {
      // Non-fatal: trigger already creates profiles row; HomeRepo also syncs.
    }
  }

  AuthFailure _mapAuthException(
    AuthException error,
    AppStrings strings, {
    bool isOtp = false,
  }) {
    final code = (error.code ?? '').toLowerCase();
    final msg = error.message.toLowerCase();

    if (code.contains('email_not_confirmed') ||
        msg.contains('email not confirmed')) {
      return AuthFailure(strings.emailNotConfirmed, isEmailNotConfirmed: true);
    }
    if (code.contains('invalid_credentials') ||
        msg.contains('invalid login credentials')) {
      return AuthFailure(strings.invalidCredentials);
    }
    if (code.contains('user_already_exists') ||
        msg.contains('already registered') ||
        msg.contains('already exists')) {
      return AuthFailure(strings.emailAlreadyInUse);
    }
    if (isOtp ||
        code.contains('otp_expired') ||
        msg.contains('token has expired') ||
        msg.contains('invalid') && msg.contains('token') ||
        msg.contains('otp')) {
      return AuthFailure(strings.otpInvalidOrExpired);
    }
    if (code.contains('over_email_send_rate_limit') ||
        code.contains('over_request_rate_limit') ||
        error.statusCode == '429' ||
        msg.contains('rate limit') ||
        msg.contains('security purposes')) {
      return AuthFailure(strings.rateLimitExceeded);
    }
    if (code.contains('weak_password') || msg.contains('password')) {
      return AuthFailure(strings.passwordTooShort);
    }
    return AuthFailure(
      error.message.isNotEmpty ? error.message : strings.authGenericError,
    );
  }
}
