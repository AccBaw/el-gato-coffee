import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/passport_stamp.dart';

class PassportService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<PassportStamp>> fetchStamps() async {
    final user = _client.auth.currentUser;

    if (user == null) {
      return [];
    }

    final response = await _client
        .from('passport_stamps')
        .select()
        .eq('user_id', user.id)
        .order('collected_at', ascending: true);

    return response.map((item) => PassportStamp.fromJson(item)).toList();
  }
}
