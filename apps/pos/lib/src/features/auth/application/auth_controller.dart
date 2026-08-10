import 'dart:async';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:data/data.dart';
import 'package:core/core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'auth_controller.g.dart';

@riverpod
class AuthController extends _$AuthController {
  StreamSubscription<AuthState>? _authStateSubscription;

  @override
  AsyncValue<Staff?> build() {
    // Default to null (LoginScreen) immediately — auth stream updates state async
    Future.microtask(() => _listenToAuthState());
    return const AsyncValue.data(null);
  }

  void _listenToAuthState() {
    final authRepo = ref.read(authRepositoryProvider);
    _authStateSubscription?.cancel();
    
    _authStateSubscription = authRepo.onAuthStateChange.listen(
      (data) async {
        final session = data.session;
        if (session == null) {
          state = const AsyncValue.data(null);
        } else {
          // Fetch staff profile when logged in
          state = const AsyncValue.loading();
          try {
            final staff = await authRepo.getCurrentStaff();
            state = AsyncValue.data(staff);
          } catch (e, st) {
            // If fetching staff fails, fall back to login
            state = const AsyncValue.data(null);
          }
        }
      },
      onError: (e, st) {
        // If auth stream errors (e.g. DB schema error), show login screen
        state = const AsyncValue.data(null);
      },
    );

    // Also check current session immediately on startup
    _checkCurrentSession(authRepo);
  }

  Future<void> _checkCurrentSession(AuthRepository authRepo) async {
    try {
      final user = authRepo.currentUser;
      if (user == null) {
        state = const AsyncValue.data(null);
        return;
      }
      final staff = await authRepo.getCurrentStaff();
      state = AsyncValue.data(staff);
    } catch (e) {
      state = const AsyncValue.data(null);
    }
  }

  Future<void> login(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      final authRepo = ref.read(authRepositoryProvider);
      await authRepo.signIn(email, password);
      // The auth state change listener will handle the rest
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> logout() async {
    state = const AsyncValue.loading();
    try {
      final authRepo = ref.read(authRepositoryProvider);
      await authRepo.signOut();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
