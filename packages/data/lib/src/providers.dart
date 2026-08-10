import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'supabase_service.dart';

// Provider for SupabaseService instance
final supabaseServiceProvider = Provider<SupabaseService>((ref) {
  return SupabaseService();
});

// Example Provider to fetch Menu Categories
final menuCategoriesProvider = FutureProvider.family<List<dynamic>, String>((ref, outletId) async {
  final service = ref.watch(supabaseServiceProvider);
  return await service.getMenuCategories(outletId);
});

// Example Provider to fetch Menu Items
final menuItemsProvider = FutureProvider.family<List<dynamic>, String>((ref, outletId) async {
  final service = ref.watch(supabaseServiceProvider);
  return await service.getMenuItems(outletId);
});
