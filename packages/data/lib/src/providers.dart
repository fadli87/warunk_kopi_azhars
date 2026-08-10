import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'supabase_service.dart';

// Provider for SupabaseService instance
final supabaseServiceProvider = Provider<SupabaseService>((ref) {
  return SupabaseService();
});
