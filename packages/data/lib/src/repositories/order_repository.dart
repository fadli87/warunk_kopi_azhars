import 'package:supabase_flutter/supabase_flutter.dart';

class OrderRepository {
  final SupabaseClient _client;

  OrderRepository(this._client);

  /// Create a new order in Supabase and return the order number
  Future<String> createOrder({
    required String outletId,
    required String staffId,
    required String orderType, // 'dine_in' or 'takeaway'
    required List<Map<String, dynamic>> items,
    required double subtotal,
  }) async {
    // Count today's orders to generate sequential order number
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day).toIso8601String();

    final existing = await _client
        .from('orders')
        .select('id')
        .eq('outlet_id', outletId)
        .gte('created_at', todayStart);

    final queueNumber = (existing as List).length + 1;
    final orderNumber = 'A${queueNumber.toString().padLeft(3, '0')}';

    // Insert order record
    final orderResponse = await _client
        .from('orders')
        .insert({
          'outlet_id': outletId,
          'staff_id': staffId,
          'order_number': orderNumber,
          'source': 'pos_counter',
          'status': 'pending',
          'payment_timing': 'upfront',
          'queue_number': queueNumber,
          'subtotal': subtotal,
          'grand_total': subtotal,
        })
        .select()
        .single();

    // Insert all order items
    final orderItems = items
        .map((item) => {
              ...item,
              'order_id': orderResponse['id'],
            })
        .toList();

    await _client.from('order_items').insert(orderItems);

    return orderNumber;
  }
}
