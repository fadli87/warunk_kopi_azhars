import 'package:core/core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRepository {
  final SupabaseClient _client;

  AuthRepository(this._client);

  /// Sign in with email and password
  Future<AuthResponse> signIn(String email, String password) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  /// Sign out
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  /// Get current logged in user from auth
  User? get currentUser => _client.auth.currentUser;

  /// Stream of auth state changes
  Stream<AuthState> get onAuthStateChange => _client.auth.onAuthStateChange;

  /// Fetch Staff profile based on the current user ID
  Future<Staff?> getCurrentStaff() async {
    final user = currentUser;
    if (user == null) return null;

    try {
      final response = await _client
          .from('staff')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (response == null) return null;
      return Staff.fromJson(response);
    } catch (e) {
      print('Error fetching staff profile: $e');
      return null;
    }
  }
}
