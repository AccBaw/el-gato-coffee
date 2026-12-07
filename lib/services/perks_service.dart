import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/perk.dart';

class PerksService {
  final SupabaseClient _client = Supabase.instance.client;
  Future<PerkStatus> fetchStatus() async => PerkStatus.fromJson(
    Map<String, dynamic>.from(await _client.rpc('available_perks') as Map),
  );
  Future<List<RefillSubscription>> fetchRefills(String userId) async {
    final rows = await _client
        .from('refill_subscriptions')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return rows.map(RefillSubscription.fromJson).toList();
  }

  Future<void> createRefill(
    int productId,
    String grind,
    int quantity,
    int interval,
    RefillDetails details,
  ) async {
    await _client.rpc(
      'create_refill_with_details',
      params: {
        'p_product_id': productId,
        'p_grind': grind,
        'p_quantity': quantity,
        'p_interval': interval,
        ...details.toRpc(),
      },
    );
  }

  Future<void> updateDetails(String id, RefillDetails details) async {
    await _client.rpc(
      'update_refill_details',
      params: {'p_id': id, ...details.toRpc()},
    );
  }

  Future<void> setStatus(String id, String status) async {
    await _client.rpc(
      'set_refill_status',
      params: {'p_id': id, 'p_status': status},
    );
  }

  Future<void> simulate(String id, String requestId) async {
    await _client.rpc(
      'simulate_refill',
      params: {'p_id': id, 'p_request_id': requestId},
    );
  }

  Future<void> confirmReceived(String id) async {
    await _client.rpc('confirm_mystery_received', params: {'p_order_id': id});
  }
}
