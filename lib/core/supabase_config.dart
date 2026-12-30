import 'package:supabase_flutter/supabase_flutter.dart';

/// Configure with:
/// flutter run --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co
///   --dart-define=SUPABASE_ANON_KEY=YOUR_PUBLIC_ANON_KEY
///
/// Never put a service_role key in the mobile app.
class FrutemBackend {
  static const _url = String.fromEnvironment('SUPABASE_URL');
  static const _anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static bool get isConfigured => _url.isNotEmpty && _anonKey.isNotEmpty;

  static Future<void> initialize() async {
    if (!isConfigured) return;
    await Supabase.initialize(url: _url, anonKey: _anonKey);
  }

  static SupabaseClient get client {
    if (!isConfigured) {
      throw StateError('لم يتم إعداد اتصال قاعدة بيانات FRUTEM بعد.');
    }
    return Supabase.instance.client;
  }
}
