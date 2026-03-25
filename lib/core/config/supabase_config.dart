/// Nilai diambil dari .env.json saat build via --dart-define-from-file.
/// Jangan hardcode credentials di sini.
class SupabaseConfig {
  static const url = String.fromEnvironment('SUPABASE_URL');
  static const anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
}
