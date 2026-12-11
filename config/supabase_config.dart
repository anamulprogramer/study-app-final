/// Supabase configuration.
class SupabaseConfig {
  static const _urlEnv = String.fromEnvironment('SUPABASE_URL');
  static const _anonKeyEnv = String.fromEnvironment('SUPABASE_ANON_KEY');

  static const String _defaultUrl = 'https://mponeihlpubjiuojgbat.supabase.co';
  static const String _defaultAnonKey = 'sb_publishable_xvPu1ywaIe3X9TWM4b0ZHQ_QMHQ-w3t';

  static String get url => _urlEnv.isNotEmpty ? _urlEnv : _defaultUrl;
  static String get anonKey => _anonKeyEnv.isNotEmpty ? _anonKeyEnv : _defaultAnonKey;

  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;
}
