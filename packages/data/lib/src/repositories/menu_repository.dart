import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../providers/supabase_provider.dart';

part 'menu_repository.g.dart';

class MenuRepository {
  final SupabaseClient _client;

  MenuRepository(this._client);

  Future<List<MenuCategory>> getCategories() async {
    final response = await _client
        .from('menu_categories')
        .select()
        .eq('is_active', true)
        .order('sort_order');
    
    return response.map((json) => MenuCategory.fromJson(json)).toList();
  }

  Future<List<MenuItem>> getMenuItems() async {
    final response = await _client
        .from('menu_items')
        .select()
        .eq('is_available', true)
        .order('sort_order');
    
    return response.map((json) => MenuItem.fromJson(json)).toList();
  }
}

@riverpod
MenuRepository menuRepository(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return MenuRepository(client);
}
