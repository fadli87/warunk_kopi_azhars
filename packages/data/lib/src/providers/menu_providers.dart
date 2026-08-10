import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../repositories/menu_repository.dart';

part 'menu_providers.g.dart';

@riverpod
Future<List<MenuCategory>> categories(Ref ref) {
  return ref.watch(menuRepositoryProvider).getCategories();
}

@riverpod
Future<List<MenuItem>> menuItems(Ref ref) {
  return ref.watch(menuRepositoryProvider).getMenuItems();
}

@riverpod
Future<List<MenuItem>> menuItemsByCategory(Ref ref, String categoryId) async {
  final allItems = await ref.watch(menuItemsProvider.future);
  return allItems.where((item) => item.categoryId == categoryId).toList();
}
