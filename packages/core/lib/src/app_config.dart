/// Client configuration, supplied with --dart-define-from-file.
class AppConfig {
  const AppConfig({required this.supabaseUrl, required this.supabaseKey});

  factory AppConfig.fromEnvironment() => const AppConfig(
    supabaseUrl: String.fromEnvironment('SUPABASE_URL'),
    supabaseKey: String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY'),
  );

  final String supabaseUrl;
  final String supabaseKey;

  bool get isConfigured => supabaseUrl.isNotEmpty && supabaseKey.isNotEmpty;
}
