import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../repositories/order_repository.dart';
import 'supabase_provider.dart';

part 'order_providers.g.dart';

@riverpod
OrderRepository orderRepository(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return OrderRepository(client);
}
