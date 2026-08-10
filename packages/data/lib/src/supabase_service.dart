import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:core/core.dart';
// Note: You will need to add supabase_flutter and core as dependencies in pubspec.yaml

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  // -- MENU --
  Future<List<MenuCategory>> getMenuCategories(String outletId) async {
    final response = await _client
        .from('menu_categories')
        .select()
        .eq('outlet_id', outletId)
        .order('sort_order');
    return response.map((e) => MenuCategory.fromJson(e)).toList();
  }

  Future<List<MenuItem>> getMenuItems(String outletId) async {
    final response = await _client
        .from('menu_items')
        .select('''
          *,
          category:menu_categories(*),
          variant_groups:variant_groups(
            *,
            options:variant_options(*)
          )
        ''')
        .eq('outlet_id', outletId)
        .eq('is_available', true)
        .order('sort_order');
    return response.map((e) => MenuItem.fromJson(e)).toList();
  }

  // -- ORDERS --
  Future<Order> createOrder(Order order) async {
    final orderData = order.toJson();
    // Remove relations and empty fields before insert
    orderData.remove('id');
    orderData.remove('created_at');
    orderData.remove('updated_at');

    final orderResponse = await _client.from('orders').insert(orderData).select().single();
    final newOrder = Order.fromJson(orderResponse);

    if (order.items != null && order.items!.isNotEmpty) {
      for (var item in order.items!) {
        final itemData = item.toJson();
        itemData['order_id'] = newOrder.id;
        itemData.remove('id');
        itemData.remove('created_at');
        
        final itemResponse = await _client.from('order_items').insert(itemData).select().single();
        final newItem = OrderItem.fromJson(itemResponse);

        if (item.variants != null && item.variants!.isNotEmpty) {
          final variantsData = item.variants!.map((v) {
            final vData = v.toJson();
            vData['order_item_id'] = newItem.id;
            vData.remove('id');
            return vData;
          }).toList();
          await _client.from('order_item_variants').insert(variantsData);
        }
      }
    }
    return newOrder;
  }
}
