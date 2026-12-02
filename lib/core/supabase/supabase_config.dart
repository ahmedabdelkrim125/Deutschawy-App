class SupabaseConfig {
  SupabaseConfig._();

  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://igubjjprwhtbprhmjrhg.supabase.co',
  );

  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_zDglkSS1KhmAyTQxc-gTNQ_QkXtLIko',
  );

  static const String authRedirectUrl = 'io.deutschawy.app://login-callback/';
}
