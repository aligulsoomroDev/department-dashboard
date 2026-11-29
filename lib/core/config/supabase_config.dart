import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  static const String supabaseUrl = 'https://dgmtdvwunwosivonzled.supabase.co';
  static const String supabaseAnonKey =
      'sb_publishable_QJSkiFKGpQcvhi6et3RvOQ_VLaulROh';

  static SupabaseClient get client => Supabase.instance.client;
}
